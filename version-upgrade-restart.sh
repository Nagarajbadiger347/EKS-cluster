#!/bin/bash
#Authors: Tim McDonald, Matt Shipman
#Used to perform a rolling restart of K8s cluster nodes by spinning up new nodes and migrating the workloads to them
#Idea based on: https://medium.com/@fairwinds/the-reactiveops-bestest-kubernetes-cluster-upgrade-f7a7589b21fb

set -e

#
# Check that required binaries are installed
#
command -v kubectl >/dev/null 2>&1 || { echo >&2 "I require kubectl but it's not installed.  Aborting."; exit 1; }
command -v aws >/dev/null 2>&1 || { echo >&2 "I require awscli but it's not installed.  Aborting."; exit 1; }

#
# Disable AWS cli output pagination
#
export AWS_PAGER=""

CLUSTER_NAME=$(kubectl config view -o jsonpath='{.contexts[?(@.name == "'$(kubectl config current-context)'")].context.cluster }')
ASGS=$(aws autoscaling describe-auto-scaling-groups --query "AutoScalingGroups[? Tags[? (Key=='KubernetesCluster') && Value=='$CLUSTER_NAME']] | [? Tags[? Key=='k8s.io/role/node' && Value =='1']]".AutoScalingGroupName --output text | awk '$1=$1')
OLD_NODES=$(kubectl get nodes -o wide | awk '$3 == "node" {print $1}')
TOTAL_NODE_COUNT=0
AUTOSCALER_ENABLED=false

if kubectl get deployment.v1.apps/cluster-autoscaler-aws-cluster-autoscaler -n ps-system > /dev/null 2>&1; then
  AUTOSCALER_ENABLED=true
fi

#
# Disable cluster-autoscaler
#
function disable_cluster_autoscaler() {
  if [[ $AUTOSCALER_ENABLED -eq true ]]; then
    printf "\nDisabling cluster-autoscaler"
    kubectl scale deployment.v1.apps/cluster-autoscaler-aws-cluster-autoscaler --replicas=0 -n ps-system
  fi
}

#
# Double desired capacity for all node ASGs
#
function double_asgs_desired() {
  for ASG in $ASGS
  do
    DESIRED_CAPACITY=$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-name $ASG --query "AutoScalingGroups[]".DesiredCapacity --output text)
    DOUBLED_CAPACITY=$((DESIRED_CAPACITY*2))
    printf "Desired capacity for ASG $ASG set at $DESIRED_CAPACITY. Increasing to $DOUBLED_CAPACITY\n"
    aws autoscaling update-auto-scaling-group --auto-scaling-group-name $ASG --desired-capacity $DOUBLED_CAPACITY
    TOTAL_NODE_COUNT=$((TOTAL_NODE_COUNT+DOUBLED_CAPACITY))
  done
  printf "Total node count across all ASGs: $TOTAL_NODE_COUNT\n"
  while [ $(kubectl get nodes -o wide | awk '$2 == "Ready" && $3 == "node" {print $3}' | wc -l) -lt $TOTAL_NODE_COUNT ];
  do
    echo "Sleeping 30s for $TOTAL_NODE_COUNT scaled-up nodes to be Ready.."
    sleep 30
    echo "$(kubectl get nodes -o wide | awk '$2 == "Ready" && $3 == "node" {print $3}' | wc -l | awk '{print $1}') out of $TOTAL_NODE_COUNT nodes Ready"
  done
  echo "Successfully scaled instance-groups"
}

#
# Cordon old nodes
#
function cordon_old_nodes() {
  printf "\nStarting Node cordon."
  for node in $OLD_NODES
  do
    echo "Cordoning "$node"."
    kubectl cordon $node
  done
}

#
# Drain old nodes
#
function drain_old_nodes() {
  printf "\nStarting Node drain with 90s interval."
  nodelist=$(kubectl get nodes | grep SchedulingDisabled | awk '{print $1}')
  nodecount=$(echo "$nodelist" | wc -l | tr -d ' ')
  progress=1
  for node in $(echo $nodelist)
  do
    echo "Draining "$node" ($progress of $nodecount)"
    kubectl drain --ignore-daemonsets --delete-local-data --force $node
    printf "Sleeping for 90 seconds..\n"
    sleep 90
    progress=$((progress+1))
  done
}

#
# Re-enable cluster-autoscaler
#
function enable_cluster_autoscaler() {
  if [[ $AUTOSCALER_ENABLED -eq true ]]; then
    printf "\nRe-enabling cluster-autoscaler"
    kubectl scale deployment.v1.apps/cluster-autoscaler-aws-cluster-autoscaler --replicas=1 -n ps-system
  fi
}

function do_upgrade() {
  disable_cluster_autoscaler
  double_asgs_desired
  cordon_old_nodes
  drain_old_nodes
  enable_cluster_autoscaler
}

echo "        K8s cluster name: $CLUSTER_NAME"
echo "cluster-autoscaler found: $AUTOSCALER_ENABLED"
echo "node Auto Scaling Groups: $ASGS"
echo "Do you wish to continue?"
select yn in "Yes" "No"; do
    case $yn in
        Yes ) do_upgrade; break;;
        No ) exit;;
    esac
done

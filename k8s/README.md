# Kubernetes build and deploy

These components provide a standardized method of building, publishing, and deploying Docker images to our Elastic Kubernetes Service clusters.

# Docker Build

This component builds a container image from a Dockerfile and publishes it to the Harbor container registry with the specified tags.

## Usage

> :warning: **Note:** You will need to include `DOCKER_REGISTRY_USER` and `DOCKER_REGISTRY_TOKEN` in your CI/CD project variables to push images to Harbor.

### Examples

Basic usage. This component will build from a `Dockerfile` at the root of the project and push `my-docker-image` with tags `latest` and the commit SHA to `harbor.vnerd.com/library/my-docker-image`.

```yml
include:
  - component: gitlab.com/pluralsight/Technology/ci-catalog/k8s/docker-build@1
    inputs:
      image_name: my-docker-image
```

You can override attributes on the job definition to customize CI behavior.

```yml
include:
  - component: gitlab.com/pluralsight/Technology/ci-catalog/k8s/docker-build@1
    inputs:
      image_name: my-docker-image

dockerBuild:
  needs: example-prereq-job
  after_script:
    - echo "Cleanup step"
```

You can rename the job (prefix with a `.` to prevent it from auto-running in your pipeline), then use the `extends` keyword to customize how and where it's used.

```yml
include:
  - component: gitlab.com/pluralsight/Technology/ci-catalog/k8s/docker-build@1
    inputs:
      job_name: .dockerBuild
      image_name: my-docker-image

myCustomBuildJob:
  extends: .dockerBuild
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
```

### Inputs

| Input | Default value | Options/Examples | Description |
| ----- | ------------- | ---------------- | ----------- |
| `build_tags` | `""` | `latest,codename,v1.0` | Comma separated list of tags to publish for the current docker build. |
| `build_version` | `${CI_COMMIT_SHORT_SHA}` | `${BUILD_VERSION}` | A build version to publish to Harbor. This is also exposed as an env variable for later jobs. |
| `docker_registry` | harbor.vnerd.com | | Docker registry to push images |
| `docker_registry_token` | `${DOCKER_REGISTRY_TOKEN}` | | Robot user auth token for the Docker registry. Set this in your CI/CD variables in GitLab. |
| `docker_registry_user` | `${DOCKER_REGISTRY_USER}` | | Robot user for the Docker registry. Set this in your CI/CD variables in GitLab. |
| `docker_service_timeout` | `60s` | | Timeout duration while checking for Docker service to be up |
| `dockerfile_path` | `Dockerfile` | `Dockerfile.service1`, `/project/subfolder/Dockerfile` | Path to the Dockerfile to use |
| `export_env` | `"true"` | `"true"`, anything else | Export certain build states into the env for later jobs. |
| `extra_build_opts` | `""` | `--quiet --no-cache --build-arg="MY_ARG=VALUE"` | Additional command line options that are passed to `docker build` |
| `harbor_project` | `library` | | Harbor project path. Typically your bounded context name |
| `image_name` | N/A | `bounded-context-api` | Docker image name |
| `job_name` | `dockerBuild` | `.dockerBuild` | The job name. Prefixing with a '.' will prevent this job from automatically running in your pipeline. |
| `multi_stage` | `""` | `build,release,listener,internal` | The stages to target and publish during a multi-stage build. |
| `pull_first` | `true` | `true`, `false` | Whether to perform a `docker pull` before building |
| `push_image` | `"true"` | `"true"`, anything else | Whether to push the docker image to the registry (useful for running `docker build --target test`) |
| `rules` | `- if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH` | | CI job rules |
| `stage` | `build` | | CI stage to run this job |
| `work_dir` | `''` | `path/to/project/` | Working directory path within your repository |

# Helm Deploy

This component deploys a Helm chart to Kubernetes using IAM authentication.

## Usage

The bounded context must have an IAM role created for the CI deploy. See the requirements section below for more information.

### Requirements

1. You must have an IAM role configured for OIDC authentication with this project.
2. Your namespace RBAC must be configured to give the IAM role you use admin privileges.
3. You must have an EKS Access Entry configured for the cluster you are connecting to.

Follow this guide for configuring all of the steps above: [Kubernetes CI/CD](https://pluralsight.atlassian.net/wiki/spaces/PE/pages/34510209117/Kubernetes+-+CI+CD)

### Examples

Basic usage. This will install the `ps-service` Helm chart to a namespace using the values provided in the `staging-values.yml` file.

```yml
include:
  - component: gitlab.com/pluralsight/Technology/ci-catalog/k8s/helm-deploy@1
    inputs:
      aws_eks_cluster_name: is-app-eks
      aws_iam_role_arn: arn:aws:iam::523344010929:role/is-mybc-ci-role-us-west-2
      environment: staging
      helm_chart_name: ps-service
      helm_release_name: boundedcontext-application
      helm_target_namespace: mynamespace
      helm_values_file: staging-values.yml
```

You can override attributes on the job definition to customize CI behavior.

```yml
include:
  - component: gitlab.com/pluralsight/Technology/ci-catalog/k8s/helm-deploy@1
    inputs:
      aws_eks_cluster_name: is-app-eks
      aws_iam_role_arn: arn:aws:iam::523344010929:role/is-mybc-ci-role-us-west-2
      environment: staging
      helm_chart_name: ps-service
      helm_release_name: boundedcontext-application
      helm_target_namespace: mynamespace
      helm_values_file: staging-values.yml

helmDeploy:
  needs: docker-build-job
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: on_success
```

You can rename the job (prefix with a `.` to prevent it from auto-running in your pipeline), then use the `extends` keyword to customize how and where it's used.

```yml
include:
  - component: gitlab.com/pluralsight/Technology/ci-catalog/k8s/helm-deploy@1
    inputs:
      aws_eks_cluster_name: ${CLUSTER_NAME}
      aws_iam_role_arn: ${DEPLOY_IAM_ARN}
      helm_chart_name: ps-service
      helm_release_name: boundedcontext-application
      helm_target_namespace: mynamespace
      helm_values_file: ${CI_ENVIRONMENT_NAME}-values.yml
      job_name: .helmDeploy

myStagingDeployJob:
  extends: .helmDeploy
  environment: staging
  variables:
    CLUSTER_NAME: is-app-eks
    DEPLOY_IAM_ARN: arn:aws:iam::523344010929:role/is-mybc-ci-role-us-west-2

myProductionDeployJob:
  extends: .helmDeploy
  environment: production
  variables:
    CLUSTER_NAME: ip-app-eks
    DEPLOY_IAM_ARN: arn:aws:iam::644138682826:role/ip-mybc-ci-role-us-west-2
```

### Inputs

| Input | Default value | Options/Examples | Description |
| ----- | ------------- | ---------------- | ----------- |
| `aws_eks_cluster_name` | N/A | `is-app-eks`, `ip-app-eks` | EKS cluster name |
| `aws_iam_role_arn` | N/A | `arn:aws:iam::523344010929:role/is-mybc-ci-role-us-west-2` | Bounded Context IAM role for CI deploy. See docs for instructions on setting up this role. |
| `aws_region` | `us-west-2` | | AWS region of the EKS cluster. |
| `build_version` | `${CI_COMMIT_SHORT_SHA}` | `${BUILD_VERSION}`, `v1.0.0` | Override this if you do not use your git hash for your version. You can use the exported `$BUILD_VERSION` env var if you are using the docker-build component. |
| `environment` | `staging` | `staging`, `production` | Deploy environment name. Typically one of `staging` or `production`. This will affect which CI/CD variables are available to this job. |
| `helm_chart_name` | N/A | `ps-service`, `ps-listener`, etc. | Helm chart name. Internal charts available at [ps-dev/charts](https://github.com/ps-dev/charts) |
| `helm_chart_version` | `''` | `1.0.1` | Chart version (defaults to latest). |
| `helm_release_name` | N/A | | Name for the helm release. Typically something like `<bounded-context>-<application>`. |
| `helm_repo` | `oci://harbor.vnerd.com/library` | | OCI Helm chart repository |
| `helm_set_literal_values` | `secret.NONE=none` | `config.opts=a,b,c,d` | Set a literal STRING value on the command line with `helm upgrade --set-literal` |
| `helm_set_values` | `secret.NONE=none` | `image.tag=${CI_COMMIT_SHA}` | Set values on the command line with `helm upgrade --set` |
| `helm_target_namespace` | N/A | | Kubernetes namespace to deploy to. Typically the bounded context name. |
| `helm_timeout` | `300s` | `60s`, `5m` | Timeout duration for a helm upgrade to fail and rollback. |
| `helm_values_file` | `''` | `staging-values.yml`, `helm/${CI_ENVIRONMENT_NAME}-values.yml` | YAML file for helm chart values. |
| `job_name` | `helmDeploy` | `.helmDeploy` | The job name. Prefixing with a '.' will prevent this job from automatically running in your pipeline |
| `rules` | `- if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH` | | CI job rules |
| `stage` | `build` | | CI stage to run this job |

## Contribute

Submit a merge request if you'd like to contribute. Please include:

- A Jira card in the merge request title.
- Tests and documentation for any new or updated components.
- Links to any additional documentation or examples.

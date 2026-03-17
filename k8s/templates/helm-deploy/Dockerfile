FROM pluralsight.jfrog.io/docker/helmpack/chart-testing:v3.12.0 AS chart-testing

# This tag should be updated with the k8s version used in the EKS cluster
FROM pluralsight.jfrog.io/docker/alpine/k8s:1.31.7

RUN pip install --no-cache-dir --break-system-packages yamale yamllint && rm -rf /root/.cache
COPY --from=chart-testing /etc/ct/chart_schema.yaml /etc/ct/chart_schema.yaml
COPY --from=chart-testing /etc/ct/lintconf.yaml /etc/ct/lintconf.yaml
COPY --from=chart-testing /usr/local/bin/ct /usr/local/bin/ct

CMD ["sh"]

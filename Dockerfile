FROM alpine

COPY devspaces-pipeline-examples-rhdh-3 /usr/local/bin

ENTRYPOINT ["devspaces-pipeline-examples-rhdh-3"]

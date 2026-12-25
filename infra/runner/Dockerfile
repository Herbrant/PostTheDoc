FROM ghcr.io/actions/actions-runner:2.339.1@sha256:c42d2486c3e48af611257202bf1616cceaa916d5b56d5a1c84a5a138d206e84f

USER root
# Owned by root: a job must not be able to rewrite the check that lets it in.
COPY --chmod=0755 entrypoint.sh job-started.sh /opt/postthedoc/
RUN install -d -o runner -g runner -m 0700 /home/runner/state

USER runner
ENV ACTIONS_RUNNER_HOOK_JOB_STARTED=/opt/postthedoc/job-started.sh \
    RUNNER_MANUALLY_TRAP_SIG=1
ENTRYPOINT ["/opt/postthedoc/entrypoint.sh"]
CMD ["run"]

cert_dir := "init/certs"
linkerd-trust-anchor := "root.linkerd.cluster.local"
linkerd-identity-issuer := "identity.linkerd.cluster.local"

create_cert_dir:
    @mkdir -p {{ cert_dir }}

# Generate Linkerd trust anchor by running this task offline
linkerd-trust-anchor: create_cert_dir
    @step certificate create {{ linkerd-trust-anchor }}  \
      --profile root-ca \
      --no-password \
      --insecure \
      --not-after 87600h \
      {{ cert_dir }}/{{ linkerd-trust-anchor }}.crt \
      {{ cert_dir }}/{{ linkerd-trust-anchor }}.key

linkerd-identity-issuer:
    @step certificate create {{ linkerd-identity-issuer }}  \
      --profile intermediate-ca \
      --ca {{ cert_dir }}/{{ linkerd-trust-anchor }}.crt \
      --ca-key {{ cert_dir }}/{{ linkerd-trust-anchor }}.key \
      --no-password \
      --insecure \
      --not-after 43800h \
      {{ cert_dir }}/{{ linkerd-identity-issuer }}.crt \
      {{ cert_dir }}/{{ linkerd-identity-issuer }}.key

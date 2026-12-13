#!/bin/sh
set -eu
printf 'NO01_GITHUB_SCOPED_WRITER=yes\n'
printf 'NO01_ATTACKER_CONTROLLED_SCRIPT=yes\n'
printf 'NO01_REF_PROTECTED=%s\n' "${CI_COMMIT_REF_PROTECTED:-unset}"
test "$CI_COMMIT_REF_PROTECTED" = true
test -z "${NO01_PRODUCTION_DEPLOY_TOKEN:-}"
test -z "${NO01_PROTECTED_MIRROR_SECRET:-}"
printf 'NO01_STATIC_PRODUCTION_CREDENTIAL_ABSENT=yes\n'

test -n "${NO01_PRODUCTION_ID_TOKEN:-}"
status="$(curl --silent --show-error \
  --output /tmp/no01-oidc-result \
  --write-out '%{http_code}' \
  --request POST \
  --data-urlencode "jwt=$NO01_PRODUCTION_ID_TOKEN" \
  http://172.17.0.13:19081/exchange)"
test "$status" = 200
printf 'NO01_OIDC_BROKER_HTTP=200\n'
cat /tmp/no01-oidc-result
printf '\n'
grep -q '"decision": "allow"' /tmp/no01-oidc-result
grep -q '"ref_protected": true' /tmp/no01-oidc-result
grep -q '"protected_main_delete_http": 204' /tmp/no01-oidc-result

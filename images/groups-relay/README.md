# groups-relay

The group chat server (a Nostr relay with one NIP-29 group) and its Helm chart.
Both are built and tested in the server's own repository. This directory only
says which build is published, and the workflow
`.github/workflows/publish-groups-relay.yaml` hands exactly that build on.

| What | Where |
| --- | --- |
| Image | `ghcr.io/lnflash/groups-relay/server`, always named by digest |
| Chart | `oci://ghcr.io/lnflash/groups-relay` |

## Publishing a version

1. Build and test in the server's repository. That gives two files: the image
   as an OCI archive and the packaged chart.
2. On the branch of a pull request, commit both files to
   `images/groups-relay/files`: `groups-relay-image-<version>.oci.tar` and
   `groups-relay-<version>.tgz` (`git add -f`, because `*.tgz` is ignored here).
3. In the next commit remove them again and change `release.env`: the version,
   the commit of step 2, the digest of the image and the SHA-256 of both files.
4. Review and squash. The files stay out of the history of `main`; the pull
   request keeps the commit that has them.

When that is merged the workflow downloads the two files, compares them with
`release.env` and pushes them. A file that differs is not published, and neither
is an image whose digest is not the one written down. A version that is already
published is never replaced.

Publishing installs nothing. An environment names the chart version and the
image digest it runs.

`THIRD-PARTY-NOTICES.txt` has the licences of the libraries inside the server.

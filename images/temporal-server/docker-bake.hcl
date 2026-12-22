variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=temporalio/temporal
  default = "v1.33.0"
}
variable "UPSTREAM_COMMIT" {
  default = "27a8c6b8ba594e23f2664f08d59dc4c5255c8c5b"
}

target "default" {
  context = "."
  args = {
    UPSTREAM_REPO   = "https://github.com/temporalio/temporal"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
  }
  tags = ["ghcr.io/plainimages/temporal-server:${UPSTREAM_TAG}"]
}

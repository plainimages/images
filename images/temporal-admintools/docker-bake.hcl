variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=temporalio/temporal
  default = "v1.33.0"
}
variable "UPSTREAM_COMMIT" {
  default = "27a8c6b8ba594e23f2664f08d59dc4c5255c8c5b"
}

variable "UPSTREAM_CLI_TAG" {
  # renovate: datasource=github-tags depName=temporalio/cli
  default = "v1.10.1"
}
variable "UPSTREAM_CLI_COMMIT" {
  default = "915a6e982d587c8b40feb3d82c3d8947c8e9e742"
}

target "default" {
  context = "."
  args = {
    UPSTREAM_REPO       = "https://github.com/temporalio/temporal"
    UPSTREAM_CLI_REPO   = "https://github.com/temporalio/cli"
    UPSTREAM_TAG        = UPSTREAM_TAG
    UPSTREAM_COMMIT     = UPSTREAM_COMMIT
    UPSTREAM_CLI_TAG    = UPSTREAM_CLI_TAG
    UPSTREAM_CLI_COMMIT = UPSTREAM_CLI_COMMIT
  }
  tags = ["ghcr.io/plainimages/temporal-admintools:${UPSTREAM_TAG}"]
}

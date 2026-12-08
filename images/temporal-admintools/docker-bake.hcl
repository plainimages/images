variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=temporalio/temporal
  default = "v1.32.3"
}
variable "UPSTREAM_COMMIT" {
  default = "c8674d7ed1aca1ffa9836bfb66e39e9d35c7745f"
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

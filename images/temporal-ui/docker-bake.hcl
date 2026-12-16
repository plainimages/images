variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=temporalio/ui
  default = "v2.60.1"
}
variable "UPSTREAM_COMMIT" {
  default = "cb1cc269d8587e277818a283c43b24b37c93e670"
}

target "default" {
  context = "."
  args = {
    UPSTREAM_REPO   = "https://github.com/temporalio/ui"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
  }
  tags = ["ghcr.io/plainimages/temporal-ui:${UPSTREAM_TAG}"]
}

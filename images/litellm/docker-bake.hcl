variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=BerriAI/litellm
  default = "v1.112.2"
}
variable "UPSTREAM_COMMIT" {
  default = "9188ff7f8306f9be0ccf5f70fd6481d4c80c19ac"
}

target "default" {
  context = "."
  args = {
    UPSTREAM_REPO   = "https://github.com/BerriAI/litellm"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
  }
  tags = ["ghcr.io/plainimages/litellm:${UPSTREAM_TAG}"]
}

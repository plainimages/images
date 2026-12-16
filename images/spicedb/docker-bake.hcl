variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=authzed/spicedb
  default = "v1.58.0"
}
variable "UPSTREAM_COMMIT" {
  default = "4ad8ea492e51cfe54e1d13c57802eca23a4f6508"
}

target "default" {
  context = "."
  args = {
    UPSTREAM_REPO   = "https://github.com/authzed/spicedb"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
  }
  tags = ["ghcr.io/plainimages/spicedb:${UPSTREAM_TAG}"]
}

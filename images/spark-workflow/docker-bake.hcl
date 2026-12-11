variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=bmds/planungs-und-genehmigungsbeschleunigung/spark-workflow
  default = "v0.2.1"
}
variable "UPSTREAM_COMMIT" {
  default = "19a86b138cb9a2393da0996100f5bcf30f805225"
}

target "default" {
  name        = "${item.component}"
  context     = "."
  dockerfile  = "${item.component}.Dockerfile"
  matrix  = {
    item = [
      {
        component = "inhaltsextraktion"
      },
      {
        component = "anonymisierung"
      },
    ]
  }
  args = {
    UPSTREAM_REPO      = "https://gitlab.opencode.de/bmds/planungs-und-genehmigungsbeschleunigung/spark-workflow"
    UPSTREAM_TAG       = UPSTREAM_TAG
    UPSTREAM_COMMIT    = UPSTREAM_COMMIT
  }
  tags = ["ghcr.io/plainimages/spark-workflow/${item.component}:${UPSTREAM_TAG}"]
}

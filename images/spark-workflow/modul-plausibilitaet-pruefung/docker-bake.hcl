target "default" {
  context = "images/spark-workflow"
  dockerfile = "modul-plausibilitaet-pruefung/Dockerfile"
  args = {
    UPSTREAM_REPO   = "https://gitlab.opencode.de/bmds/planungs-und-genehmigungsbeschleunigung/spark-workflow"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
  }
  platforms = ["linux/amd64"]
  tags = ["ghcr.io/plainimages/spark-workflow/modul-plausibilitaet-pruefung:${UPSTREAM_TAG}"]
}

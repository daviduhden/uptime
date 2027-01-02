# Check the generated templates without evaluating Actions expressions.
require "yaml"

def workflow(name)
  YAML.safe_load(File.read(".github/workflows/#{name}.yml"))
end

site = workflow("site")
# Psych accepts the unquoted YAML 1.1 key on as a boolean.
events = site.fetch("on") { site.fetch(true) }
abort "Site asset pushes must target main" unless events.dig("push", "branches") == ["main"]
job = site.fetch("jobs").fetch("release")
guard = "github.ref == 'refs/heads/main' && !contains(github.event.head_commit.message, '[skip ci]')"
abort "Review site publication guard" unless job["if"] == guard
checkout = job.fetch("steps").find { |step| step["uses"].to_s.start_with?("actions/checkout@") }
abort "Site checkout must use the event commit" unless checkout&.dig("with", "ref") == '${{ github.sha }}'

setup = workflow("setup").fetch("jobs").fetch("release")
abort "Review setup publication guard" unless setup["if"] == "github.ref == 'refs/heads/main'"
source = setup.fetch("steps").find { |step| step["uses"].to_s.start_with?("actions/checkout@") }
abort "Setup checkout must use main" unless source&.dig("with", "ref") == "refs/heads/main"

config = YAML.safe_load(File.read(".upptimerc.yml"))
abort "Review contextual secret allowlist" unless config["secrets"] == []
%w[response-time setup uptime].each do |name|
  steps = workflow(name).fetch("jobs").fetch("release").fetch("steps")
  contexts = steps.filter_map { |step| step.dig("env", "SECRETS_CONTEXT") }
  abort "Review contextual secrets in #{name}" unless contexts == ["{}"]
end

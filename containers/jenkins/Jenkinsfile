// Checks for pull requests and for main, and a daily image scan of main.
// See README.md.
// Nothing here deploys.
pipeline {
  agent { label 'practice' }

  // New vulnerabilities are published against images that have not changed.
  triggers { cron(env.BRANCH_NAME == 'main' ? 'TZ=Europe/Madrid\nH 15 * * *' : '') }

  stages {
    stage('Checks') {
      parallel {
        // plain: Looks for mistakes in the small programs that run chores.
        stage('Check scripts') {
          steps {
            // Every shell script tracked by Git. If none is found, ShellCheck
            // gets no files and fails, so the check cannot pass without checking.
            sh "git ls-files -z -- '*.sh' | xargs -0 shellcheck"
          }
        }

        // plain: Looks for mistakes in the Python code.
        stage('Lint Python') {
          steps {
            sh 'ruff check .'
          }
        }

        // plain: Makes sure the settings files and dashboards can be read.
        stage('Validate configs') {
          steps {
            sh '''
              # YAML syntax of the Compose files and the Grafana, Loki and
              # Alloy provisioning. Style rules are relaxed: only errors fail.
              git ls-files -z -- '*.yaml' '*.yml' | xargs -0 yamllint -d "{extends: relaxed, rules: {line-length: disable}}"

              # The Grafana dashboards must be valid JSON.
              git ls-files -z -- 'containers/observability/grafana/dashboards/*.json' | xargs -0 -n1 python3 -m json.tool > /dev/null

              # Alloy checks the syntax of each config. It does not run it.
              # The WAL buffer in loki.write needs the experimental level.
              git ls-files -z -- 'containers/observability/alloy/*.alloy' | xargs -0 -n1 alloy validate --stability.level=experimental
            '''
          }
        }
      }
    }

    // plain: Looks for known security holes in the software we run.
    stage('Scan images') {
      // Slow (it downloads each image's layers and the vulnerability database),
      // so only once a day and when a Compose file changes.
      when { anyOf { triggeredBy 'TimerTrigger'; changeset 'containers/*/compose.yaml' } }
      steps {
        sh '''
          rm -rf trivy && mkdir trivy
          # Every pinned image of the Compose projects. The local builds
          # (tag :local) are not in a registry.
          images=$(git ls-files -z -- 'containers/*/compose.yaml' | xargs -0 cat | sed -n 's/^ *image: *//p' | grep -v ':local$' | sort -u)
          for image in $images; do
            name=$(echo "$image" | tr '/:' '__')
            trivy image --quiet --cache-dir /tmp/trivy-cache --scanners vuln               --severity HIGH,CRITICAL --ignore-unfixed --ignorefile .trivyignore.yaml               --format json --output "trivy/$name.json" "$image"
          done
          # Report every image. Only a CRITICAL finding that has a fix and is not
          # accepted in .trivyignore.yaml fails the build.
          python3 - <<'PY'
import glob, json, sys
critical = 0
for path in sorted(glob.glob('trivy/*.json')):
    counts = {}
    for result in json.load(open(path)).get('Results', []):
        for v in result.get('Vulnerabilities') or []:
            counts[v['Severity']] = counts.get(v['Severity'], 0) + 1
            if v['Severity'] == 'CRITICAL':
                critical += 1
                print('CRITICAL', path, v['VulnerabilityID'], v['PkgName'], v['InstalledVersion'], '->', v.get('FixedVersion'))
    print(f"{path}: {counts or 'clean'}")
sys.exit(1 if critical else 0)
PY
        '''
      }
      post {
        always {
          archiveArtifacts artifacts: 'trivy/*.json', allowEmptyArchive: true
        }
      }
    }
  }

  post {
    success {
      echo 'Pipeline passed.'
    }
    aborted {
      echo 'Pipeline was aborted before finishing.'
    }
    failure {
      echo 'Pipeline failed.'
    }
  }
}

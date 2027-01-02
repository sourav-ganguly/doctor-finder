# Firebase Hosting from GitHub Actions

Before the first merge, a Google Cloud project administrator can run the
following commands once in [Cloud Shell](https://shell.cloud.google.com/?project=find-the-doc).
They create a dedicated deployment identity in `find-the-doc`. The workflow
uses [Workload Identity Federation](https://cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines)
to obtain short-lived credentials for the [Firebase CLI](https://firebase.google.com/docs/cli#cli-ci-systems).
There is no service account key or Firebase token to store in GitHub.

## Configure access

The provider checks the numeric owner and repository IDs for
`sourav-ganguly/doctor-finder`, the workflow path, the push event and the
`main` ref. Protect `main` and review workflow changes carefully because anyone
who can change that workflow on `main` can use its Hosting permissions.

```bash
project=find-the-doc
account=github-hosting@find-the-doc.iam.gserviceaccount.com
pool=projects/215985399904/locations/global/workloadIdentityPools/doctor-finder

gcloud services enable iam.googleapis.com iamcredentials.googleapis.com \
  sts.googleapis.com firebasehosting.googleapis.com --project="$project"

gcloud iam service-accounts create github-hosting --project="$project" \
  --display-name="Doctor Finder Hosting deployment"

gcloud projects add-iam-policy-binding "$project" \
  --member="serviceAccount:$account" --role=roles/firebasehosting.admin \
  --condition=None

gcloud iam workload-identity-pools create doctor-finder \
  --location=global --project="$project"

gcloud iam workload-identity-pools providers create-oidc github \
  --project="$project" --location=global --workload-identity-pool=doctor-finder \
  --issuer-uri=https://token.actions.githubusercontent.com \
  --attribute-mapping="google.subject=assertion.sub,attribute.repository_id=assertion.repository_id" \
  --attribute-condition="assertion.repository_owner_id == '4629457' && assertion.repository_id == '920107924' && assertion.event_name == 'push' && assertion.ref == 'refs/heads/main' && assertion.workflow_ref == 'sourav-ganguly/doctor-finder/.github/workflows/flutter-ci.yml@refs/heads/main'"

gcloud iam service-accounts add-iam-policy-binding "$account" \
  --project="$project" --role=roles/iam.workloadIdentityUser \
  --member="principalSet://iam.googleapis.com/$pool/attribute.repository_id/920107924"
```

## Verify a release

After merging, open the **Flutter CI** run for the push to `main`. The check
job verifies the commit against GitHub's merged PRs and uploads the release
website. **Deploy to Firebase Hosting** serializes deployments and checks the
current branch tip before publishing to <https://find-the-doc.web.app>.

If access was still propagating at merge time, rerun the failed job from the
original push run while the commit is still current. The artifact is retained
for one day. After that, rerun all jobs from that push to rebuild it.

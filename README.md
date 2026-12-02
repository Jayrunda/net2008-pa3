# Log summary pipeline

Builds a Docker-based log summary and publishes it with nginx using Terraform and Ansible.

Install Docker Desktop, Terraform, Python 3, Ansible, and the `community.docker` collection.
Start Docker Desktop, then install the collection with `ansible-galaxy collection install community.docker`.
Copy the supplied `PA3_sample.log` to `data/access.log`.
Set `student_id_last4` and, optionally, `report_port` in `infra/terraform.tfvars`.
Run `./run.sh` and open the reported URL; results are saved in `evidence/`.
Run `./run.sh destroy` to remove the containers, network, and volume.

# Host configuration

- This repository configures hosts. Do not add a Compose stack here: it goes in
  `homelab-compose`, whose README says which repository holds what. The stacks
  under `containers/` move there one by one, when there is another reason to
  change them.
- Before proposing or making a change, say what else it affects and where it
  breaks these rules or common practice. Several machines and running stacks
  read files straight from this tree.
- The repository is public. No secrets or `.env` files. Do not add operating
  system or package versions.

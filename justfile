set positional-arguments

# Provision the local device, optionally selecting comma-separated role tags.
run roles="":
    @case "$1" in \
        "") exec ansible-playbook site.yml -K ;; \
        all) exec ansible-playbook site.yml -K --tags base,optional_roles ;; \
        *) exec ansible-playbook site.yml -K --tags "base,$1" ;; \
    esac

# Install the required Ansible Galaxy collections.
req:
    ansible-galaxy collection install -r requirements.yml

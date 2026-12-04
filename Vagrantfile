Vagrant.configure("2") do |config|
  # Máquina base. Si existe una box "CIBERFP_BOX" la usa, si no, utiliza la box de Bento
  config.vm.box = ENV.fetch("CIBERFP_BOX", "bento/ubuntu-24.04")
  
  config.vm.hostname = "puesto-muralla"
  
  config.vm.synced_folder ".", "/vagrant", disabled: true
  
  # Provider
  config.vm.provider "virtualbox" do |vb|
    vb.memory = 2048
    vb.cpus = 2
  end

  # Provision
  config.vm.provision "file", source: "scripts/evidencias.py", destination: "/tmp/ciberfp-evidencias.py"
  config.vm.provision "file", source: "scripts/servicios.py", destination: "/tmp/ciberfp-servicios.py"
  config.vm.provision "file", source: "scripts/red.sh", destination: "/tmp/ciberfp-red.sh"
  config.vm.provision "file", source: "scripts/comprobar.sh", destination: "/tmp/ciberfp-comprobar.sh"

  config.vm.provision "shell", path: "provision.sh"
end

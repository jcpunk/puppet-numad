# @summary Manage numad service and config
#
# This class will manage the numad service and associated config.
#
# @example
#   include numad
#
# @param package_manage Whether to manage the numad package(s). Defaults to true.
# @param package_ensure Ensure state for the numad package(s). Defaults to 'installed'.
# @param package_names Array of package names to manage. Defaults to ['numad'].
# @param service_name Name of the numad service. Defaults to 'numad.service'.
# @param service_ensure Ensure state for the numad service. Defaults to 'running'.
# @param service_enable Whether to enable the numad service. Defaults to true.
# @param numad_binary Absolute path to the numad binary. Defaults to '/usr/bin/numad'.
# @param numad_arguments Optional array of arguments to pass to numad. Defaults to undef.
class numad (
  Boolean $package_manage = true,
  String $package_ensure  = 'installed',
  Array[String] $package_names = ['numad'],
  String $service_name    = 'numad.service',
  Stdlib::Ensure::Service $service_ensure = 'running',
  Boolean $service_enable = true,
  Stdlib::Absolutepath $numad_binary = '/usr/bin/numad',
  Optional[Array] $numad_arguments   = undef
) {
  if $package_manage {
    package { $package_names:
      ensure => $package_ensure,
      notify => Systemd::Unit_file[$service_name],
    }
  }

  if $service_ensure == 'running' {
    $unitfile_active = true
  } else {
    $unitfile_active = false
  }

  systemd::unit_file { $service_name:
    path   => '/usr/lib/systemd/system',
    enable => $service_enable,
    active => $unitfile_active,
  }

  if ! $numad_arguments.empty() {
    $dropin_params = {
      'numad_binary'    => $numad_binary,
      'numad_arguments' => $numad_arguments,
    }

    systemd::dropin_file { 'puppet.conf':
      unit           => $service_name,
      content        => epp('numad/etc/systemd/system/numad.service.d/puppet.conf.epp', $dropin_params),
      notify_service => true,
    }
  }
}

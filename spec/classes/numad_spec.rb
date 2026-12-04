# frozen_string_literal: true

require 'spec_helper'

describe 'numad' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile }
    end
  end

  context 'without parameters' do
    let(:facts) do
      {
        'path' => '/bin:/usr/bin',
      }
    end

    it { is_expected.to compile.with_all_deps }
    it {
      is_expected.to contain_package('numad')
        .with_ensure('installed')
        .that_notifies('Service[numad.service]')
    }

    it {
      is_expected.to contain_service('numad.service')
        .with_ensure(true)
        .with_enable(true)
      is_expected.not_to contain_file('/etc/systemd/system/numad.service.d/puppet.conf')
    }
  end

  context 'with package_names parameter as array' do
    let(:facts) do
      {
        'path' => '/bin:/usr/bin',
      }
    end
    let(:params) do
      {
        'package_names' => ['numad', 'numad-contrib']
      }
    end

    it { is_expected.to compile.with_all_deps }
    it {
      is_expected.to contain_package('numad')
        .with_ensure('installed')
      is_expected.to contain_package('numad-contrib')
        .with_ensure('installed')
    }
  end

  context 'with package_names as non-array should fail' do
    let(:facts) do
      {
        'path' => '/bin:/usr/bin',
      }
    end
    let(:params) do
      {
        'package_names' => 'numad'
      }
    end

    it { is_expected.to compile.and_raise_error(%r{parameter 'package_names' expects an Array value, got String}) }
  end

  context 'when given values for arguments' do
    let(:facts) do
      {
        'path' => '/bin:/usr/bin',
      }
    end
    let(:params) do
      {
        'numad_arguments' => [ '-i 15', '-C 1']
      }
    end

    it {
      is_expected.to contain_file('/etc/systemd/system/numad.service.d/puppet.conf')
        .with_ensure('file')
        .with_owner('root')
        .with_group('root')
        .with_mode('0444')
        .that_notifies('Service[numad.service]')
        .with_content(%r{\[Service\]})
        .with_content(%r{^ExecStart=$})
        .with_content(%r{^ExecStart=\/usr\/bin\/numad -i 15 -C 1$})
    }

    it {
      is_expected.to contain_systemd__unit_file('numad.service')
        .with_path('/usr/lib/systemd/system')
        .with_enable(true)
        .with_active(true)
    }

    it {
      is_expected.to contain_systemd__manage_dropin('puppet.conf')
        .with_unit('numad.service')
        .with_ensure('present')
        .with_notify_service(true)
        .with_service_entry('ExecStart' => ['', '/usr/bin/numad -i 15 -C 1'])
    }
  end
end

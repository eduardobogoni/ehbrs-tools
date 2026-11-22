# frozen_string_literal: true

module EhbrsRubyUtils
  module Finances
    module BbBrowser
      class DockerImage < ::EacDocker::Images::Templatized
        URL_SCHEMES = %w[http https].freeze
        WARSAW_INSTALLER_BASENAME = 'warsaw.deb'
        WARSAW_INSTALLER_ENVVAR = 'WARSAW_INSTALLER_PATH'

        class << self
          def create
            new.tag(name.variableize)
          end
        end

        # @return [String]
        def warsaw_installer_help
          "#{WARSAW_INSTALLER_ENVVAR}: caminho ou URL do pacote .deb do Warsaw (obrigatório para " \
            'construir a imagem).'
        end

        protected

        # @return [void]
        def write_in_provide_dir
          super
          write_warsaw_installer(provide_dir.join(WARSAW_INSTALLER_BASENAME))
        end

        # @return [String]
        # @raise [RuntimeError]
        def warsaw_installer_source
          ENV.fetch(WARSAW_INSTALLER_ENVVAR) do
            raise "Environment variable \"#{WARSAW_INSTALLER_ENVVAR}\" not set (Path or URL " \
                  'to a Warsaw .deb package)'
          end
        end

        # @param target [Pathname]
        # @return [void]
        def write_warsaw_installer(target)
          if URL_SCHEMES.include?(warsaw_installer_source.to_uri.scheme)
            ::EacEnvs::Http::Request.new.url(warsaw_installer_source).response.write_body(target)
          else
            ::FileUtils.cp(warsaw_installer_source, target)
          end
        end
      end
    end
  end
end

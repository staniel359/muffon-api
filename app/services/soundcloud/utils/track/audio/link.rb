module SoundCloud
  module Utils
    module Track
      module Audio
        class Link < SoundCloud::Base
          FILE_EXTENSION = 'mp4'.freeze
          FORMATS = %w[mp3 aac].freeze
          PROTOCOLS_DATA = {
            plain: 'hls',
            encrypted: 'ctr-encrypted-hls'
          }.freeze

          include Muffon::Mixins::Processing::Audio

          def call
            check_args

            data
          end

          private

          def required_args
            %i[
              track_id
              raw_track_data
            ]
          end

          def data
            create_audio_folder

            (retrieve_audio && audio_link).presence
          end

          def retrieve_audio
            if audio_encrypted?
              retrieve_encrypted_audio
            else
              retrieve_plain_audio
            end
          end

          def audio_encrypted?
            matched_raw_audio_link_data.dig(
              'format',
              'protocol'
            ) == PROTOCOLS_DATA[:encrypted]
          end

          def matched_raw_audio_link_data
            @matched_raw_audio_link_data ||=
              raw_audio_links.find do |raw_audio_link_data|
                matched_link?(
                  raw_audio_link_data:
                )
              end
          end

          def raw_audio_links
            @args[:raw_track_data].dig(
              'media',
              'transcodings'
            )
          end

          def matched_link?(
            raw_audio_link_data:
          )
            matched_format?(
              raw_audio_link_data:
            ) &&
              raw_audio_link_data.dig(
                'format',
                'protocol'
              ).in?(
                PROTOCOLS_DATA.values
              )
          end

          def matched_format?(
            raw_audio_link_data:
          )
            FORMATS.any? do |audio_format|
              raw_audio_link_data['preset'].starts_with?(
                audio_format
              )
            end
          end

          def retrieve_encrypted_audio
            SoundCloud::Utils::Track::Audio::Link::Encrypted.call(
              track_id: @args[:track_id],
              raw_playlist_data:
            )
          end

          def raw_playlist_data
            Muffon::Request.call(
              url: raw_playlist_request_url,
              method: 'GET',
              params: request_params,
              proxy: request_proxy
            )
          end

          def raw_playlist_request_url
            matched_raw_audio_link_data['url']
          end

          def retrieve_plain_audio
            SoundCloud::Utils::Track::Audio::Link::Plain.call(
              track_id: @args[:track_id],
              raw_playlist_data:
            )
          end
        end
      end
    end
  end
end

require 'm3u8'

module SoundCloud
  module Utils
    module Track
      module Audio
        class Link
          class Encrypted < SoundCloud::Utils::Track::Audio::Link
            def call
              check_args

              data
            end

            private

            def required_args
              %i[
                track_id
                raw_playlist_data
              ]
            end

            def data
              save_temporary_playlist_file

              download_playlist_as_temporary_audio_file &&
                decrypt_temporary_audio_file &&
                delete_temporary_audio_file
            end

            def save_temporary_playlist_file
              temporary_playlist_file.write(
                raw_playlist_text
              )

              temporary_playlist_file.flush
            end

            def temporary_playlist_file
              @temporary_playlist_file ||=
                Tempfile.new(['', '.m3u8'])
            end

            def temporary_file_prefix
              @temporary_file_prefix ||=
                "temp_#{SecureRandom.hex(4)}"
            end

            def download_playlist_as_temporary_audio_file
              return test_temporary_file_path if test?

              system(
                "yt-dlp \
                  --allow-unplayable-formats \
                  --enable-file-urls \
                  'file://#{temporary_playlist_file.path}' \
                  --concurrent-fragments 5 \
                  --output #{temporary_file_path} \
                  --proxy '#{request_proxy}'"
              )
            end

            def test_temporary_file_path
              File.write(
                temporary_file_path,
                ''
              )
            end

            def temporary_file_path
              "public/#{audio_folder}/" \
                "#{temporary_file_prefix}_" \
                "#{audio_file_name_with_extension}"
            end

            def decrypt_temporary_audio_file
              system(
                "mp4decrypt \
                  --key #{initial_value}:#{decryption_key} \
                  #{temporary_file_path} public/#{audio_path}"
              )
            end

            def initial_value
              decryption_key_item
                .iv
                .sub(
                  '0x',
                  ''
                )
            end

            def decryption_key_item
              @decryption_key_item ||=
                playlist
                .items
                .find do |raw_item|
                  raw_item.is_a?(M3u8::KeyItem) &&
                    raw_item.method == 'SAMPLE-AES'
                end
            end

            def playlist
              M3u8::Playlist.read(
                raw_playlist_text
              )
            end

            def raw_playlist_text
              @raw_playlist_text ||=
                Muffon::Request.call(
                  url: playlist_request_url,
                  method: 'GET',
                  proxy: request_proxy,
                  response_type: 'plain'
                )
            end

            def playlist_request_url
              raw_playlist_data['url']
            end

            def raw_playlist_data
              @args[:raw_playlist_data]
            end

            def decryption_key
              `python#{PYTHON_VERSION} \
                ./lib/soundcloud/key_retriever.py \
                --pssh '#{pssh}' \
                --token '#{licence_token}' \
                --user_agent '#{REQUEST_USER_AGENT}'`
            end

            def pssh
              decryption_key_item
                .uri
                .split(
                  'base64,'
                )[1]
            end

            def licence_token
              raw_playlist_data['licenseAuthToken']
            end

            def delete_temporary_audio_file
              File.delete(
                temporary_file_path
              )
            end
          end
        end
      end
    end
  end
end

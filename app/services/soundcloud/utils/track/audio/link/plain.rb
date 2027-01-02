module SoundCloud
  module Utils
    module Track
      module Audio
        class Link
          class Plain < SoundCloud::Utils::Track::Audio::Link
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
              return audio_path if test?

              system(
                "ffmpeg \
                  -i '#{playlist_request_url}' \
                  -y \
                  -movflags faststart \
                  -c:a copy \
                  #{'-bsf:a aac_adtstoasc' unless mp3_format?} \
                  -loglevel error \
                  -http_proxy '#{request_proxy}' \
                  public/#{audio_path}"
              )
            end

            def playlist_request_url
              raw_playlist_data['url']
            end

            def raw_playlist_data
              @args[:raw_playlist_data]
            end

            def mp3_format?
              playlist_request_url.include?(
                '.mp3'
              )
            end
          end
        end
      end
    end
  end
end

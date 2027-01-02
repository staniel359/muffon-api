module Spec
  module Helpers
    module SoundCloud
      module Track
        def soundcloud_track_albums_data
          {track: {:albums=>[], :artist=>{:name=>"Wild_Nothing"}, :artists=>[{:name=>"Wild_Nothing", :source=>{:id=>3820545, :name=>"soundcloud"}}], :source=>{:id=>12472418, :links=>{:original=>"https://soundcloud.com/wildnothing/chinatown", :streaming=>"https://song.link/sc/12472418"}, :name=>"soundcloud"}, :title=>"Chinatown"}}
        end

        def soundcloud_track_info_data
          {track: {artist: {name: "Wild_Nothing"}, artists: [{name: "Wild_Nothing", source: {id: 3820545, name: "soundcloud"}}], audio: {link: "http://localhost:4001/media/audio/soundcloud/12472418.mp4", present: true}, duration: 198, image: {extrasmall: "https://i1.sndcdn.com/artworks-000005813687-l755p4-t67x67.jpg", large: "https://i1.sndcdn.com/artworks-000005813687-l755p4-t500x500.jpg", medium: "https://i1.sndcdn.com/artworks-000005813687-l755p4-t300x300.jpg", original: "https://i1.sndcdn.com/artworks-000005813687-l755p4-t500x500.jpg", small: "https://i1.sndcdn.com/artworks-000005813687-l755p4-large.jpg"}, listeners_count: 0, player_id: "1-12472418", profiles_count: 0, source: {id: 12472418, links: {original: "https://soundcloud.com/wildnothing/chinatown", streaming: "https://song.link/sc/12472418"}, name: "soundcloud"}, tags: [{name: "Pop"}], title: "Chinatown", with_more: {tags: false}}}
        end

        def soundcloud_track_info_audio_encrypted_data
          {track: {artist: {name: "Wild_Nothing"}, artists: [{name: "Wild_Nothing", source: {id: 3820545, name: "soundcloud"}}], audio: {link: "http://localhost:4001/media/audio/soundcloud/275264872.mp4", present: true}, duration: 198, image: {extrasmall: "https://i1.sndcdn.com/artworks-tblvIrzDQLEZ-0-t67x67.jpg", large: "https://i1.sndcdn.com/artworks-tblvIrzDQLEZ-0-t500x500.jpg", medium: "https://i1.sndcdn.com/artworks-tblvIrzDQLEZ-0-t300x300.jpg", original: "https://i1.sndcdn.com/artworks-tblvIrzDQLEZ-0-t500x500.jpg", small: "https://i1.sndcdn.com/artworks-tblvIrzDQLEZ-0-large.jpg"}, listeners_count: 0, player_id: "1-275264872", profiles_count: 0, source: {id: 275264872, links: {original: "https://soundcloud.com/wildnothing/chinatown-1", streaming: "https://song.link/sc/275264872"}, name: "soundcloud"}, tags: [{name: "Alternative"}], title: "Chinatown", with_more: {tags: false}}}
        end

        def soundcloud_track_description_data
          {:track=>{:description=>"Joy Orbsion is someone we have a long and fruitful relationship with here at Dekmantel. He is, and always has been, a pure embodiment of UK dance music. His sound is steeped in English musical history (often explicitly in the form of sampled monologues) but also very much makes a new history of its own. He’s had countless underground hits from his definitive post-dubstep breakthrough ‘Hyph Mngo’ to his peak time tech tools with Boddika, and each one marks a mini reinvention of his style. What ties them all together, though, is O’Grady’s unique penchant for blending garage, bass, funky, house, techno and old school jungle into his own fresh concoctions. \n\nThe two hour podcast he has served up here -as a perfect warm up to our festival this weekend- is split into two parts. Says the artist himself, “the first half is basically a way of showcasing producers that are doing great things at the moment and is completely made up of new, unreleased music, and the second half is basically winding things down with a load of stuff from my record collection. A come down, of sorts.” Starting with a spoken word snippet from his jungle playing uncle Ray Keith, the mix is initially atmospheric and moody, with sleek and stripped back drums and smeared synths making for a heady and intimate mood. After picking up through skewed bass patterns and skeletal techno, the second half seduces with elegiac rhythms, jazz selections and spoken word tracks as well as delicious soul sounds, reggae and stoned broken beat.  The results show exactly where Orbison is at musically, as well as offering an insight into where he has come from."}}
        end

        def soundcloud_track_links_data
          {:track=>{:links=>{:original=>"https://soundcloud.com/wildnothing/chinatown", :streaming=>"https://song.link/sc/12472418"}}}
        end
      end
    end
  end
end

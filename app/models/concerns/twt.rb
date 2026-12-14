# coding: utf-8

#require "active_support/core_ext/numeric/conversions"

require_relative "url_txt_reader"

# =============================================================================
# 
# =============================================================================
module Twt
    extend ActiveSupport::Concern

    TWT_DOMAIN_NAME_ORIG = %!twitter.com!
    TWT_DOMAIN_NAME_ELON = %!x.com!
    TWT_DOMAIN_NAME = TWT_DOMAIN_NAME_ELON

    TWT_HTTP_URL = %!https://#{TWT_DOMAIN_NAME}!

    TWT_USER_DEV = "TwitterDev" #"i"でよい?
    TWT_USER_I = "i"

    TWT_RGX_URL_BASE = ""
    TWT_RGX_URL = %r!https?://(?:x|twitter)\.com/\w+/status/(\d+)!

    TWT_POST_URL_RGX = %r!https?://(?:x|twitter)\.com/(\w+)/status/(\d+)!
    TWT_POST_PHOTO_URL_RGX = %r!https?://(?:x|twitter)\.com/(\w+)/status/(\d+)/photo!
    TWT_POST_VIDEO_URL_RGX = %r!https?://(?:x|twitter)\.com/(\w+)/status/(\d+)/video!

    TWT_URL_SCREEN_NAME_RGX2 = %r!(https?://(?:x|twitter)\.com/(\w+))!

    TWT_URL_SCREEN_NAME_RGX = %r!(?:x|twitter)\.com/(\w+)!
    TWT_TOP_SCREEN_NAME_RGX = /^(\w+)\s?/
    #TWT_AT_SCREEN_NAME_RGX = /\(@(\w+)\)/
    TWT_AT_SCREEN_NAME_RGX = /^(\w+)/

    TWT_MEDIA_URL_FULL_RGX = %r!https://pbs.twimg.com/media/(\w+)?format=jpg&name=medium!
    TWT_MEDIA_URL_PART_RGX = %r!/media/(\w+)!

    TWT_SP_FILENAME_RGX = /(\d{8}_\d{6})/

    TMP_DIR_PATH = "public/d_dl/"

    TWT_CURRENT_DIR_PATH = TMP_DIR_PATH + "Twitter/"
    TWT_TMP_DIR_PATH     = TMP_DIR_PATH + "Twitter-/"
    TWT_TMP_DIR_PATH_A   = TMP_DIR_PATH + "Twitter-/a/"
    TWT_SP_DIR_PATH      = TMP_DIR_PATH + "twitter_sp/"
    TWT_SP_DIR2_PATH     = TMP_DIR_PATH + "twitter_sp2/"

    TWT_SP_VIDEO_DIR_PATH = TMP_DIR_PATH + "twt_mov/twt_mov/"

    TWT_VDH_DIR_PATH = TMP_DIR_PATH + "vdh/"

    TWT_ARCHIVE_DIR_PATH = "public/twt"
    TWT_DIRLIST_TXT_PATH = "#{TWT_ARCHIVE_DIR_PATH}/dirlist.txt"

    #UL_FREQUECNTY_THRESHOLD = 25
    UL_FREQUECNTY_THRESHOLD = 50
    RATING_THRESHOLD = 83#83#78#80

    FILENUM_T = 750

    ### ###
    FILESIZE_A_THRESHOLD_KB = 300
    FILESIZE_A_THRESHOLD = FILESIZE_A_THRESHOLD_KB * 1024

    FILESIZE_B_THRESHOLD_KB = 650#750
    FILESIZE_B_THRESHOLD = FILESIZE_B_THRESHOLD_KB * 1024

    FILESIZE_THRESHOLD_KB = FILESIZE_B_THRESHOLD_KB + 50
    FILESIZE_THRESHOLD = FILESIZE_THRESHOLD_KB * 1024

    FILESIZE_V_HUGE_KB = 1300#1500
    FILESIZE_V_HUGE = FILESIZE_V_HUGE_KB * 1024

    ### ###
    UPLOAD_FREQ_THRE_V = 30#25
    UPLOAD_FREQ_THRE_N = 200

    ### ###
    FILESIZE_SAMPLE_N = 100

    TWT_PIC_N_MAX = 20

    def self.include_tweet_id?(tweet_id, path)
        n_list = File.basename(path).scan(/\d+/)
        tweet_id.presence and n_list.include? tweet_id.to_s
    end

    def self.get_twt_tweet_ids_from_txts(twtid)
        txts = UrlTxtReader::get_url_txt_contents_uniq_ary([])
        twt_ids = get_tweet_ids(txts, twtid)
        twt_ids
    end

    def self.get_tweet_id_from_url(url, hoge=false)
        tweet_id = nil
        if url =~ TWT_RGX_URL
            tweet_id = $1.to_i
        elsif hoge and url.strip =~ /^(\d+)$/
            tweet_id = $1.to_i
        end
        tweet_id
    end
    
    def self.get_tweet_ids(txts, twtid)
        twt_ids = []
        rgx = %r!https?://(?:x|twitter)\.com/#{twtid}/status/(\d+)!
        txts.each do |line|
            line.chomp!
            if line =~ rgx
                tweet_id = $1
                if tweet_id.size < 19
                    msg = %![#{__FILE__}:#{__LINE__}) #{__method__}()] ★不正tweet id？★"#{tweet_id}@#{twtid}"!
                    Rails.logger.warn(msg)
                    next #危険なので処理対象外とする
                end
                twt_ids << tweet_id.to_i
            else
                #puts line
            end
        end
        twt_ids.sort.uniq
    end

    def self.get_dir_path_by_twtid(twt_root, twtid)
        puts %!twt_root="#{twt_root}", twtid="#{twtid}"!
        wk_twt_screen_name = twtid.downcase
        Dir.glob(twt_root).each do |path|
            if File.basename(path).downcase =~ TWT_TOP_SCREEN_NAME_RGX
                #STDERR.puts %!"#{path}"!
                id = $1
                if wk_twt_screen_name == id
                    puts %!get_dir_path_by_twtid("#{twtid}"):path="#{path}"!
                    return path
                end
            end
        end
        ""
    end

    def self.get_twt_user_path_list(path, wc, twtid)
        twt_root = Rails.root.join(path).to_s + wc
        dirpath = get_dir_path_by_twtid(twt_root, twtid)
        if dirpath != ""
            STDERR.puts %!"#{twt_root}"/@#{twtid}!
        end
        UrlTxtReader::get_path_list(dirpath)
    end

    def self.get_pic_filelist(twtid, read_archive=true)
        path_list = []

        if read_archive
            tpath = get_twt_path_from_dirlist(twtid)
            STDERR.puts %![get_pic_filelist] twtid="#{twtid}" archive dir path="#{tpath}"!

            path_list << UrlTxtReader::get_path_list(tpath)
        end

        path_list << get_twt_user_path_list(TWT_CURRENT_DIR_PATH, "*/", twtid)

        if Dir.exist?(TWT_TMP_DIR_PATH_A)
            #twt_root = Rails.root.join(TWT_TMP_DIR_PATH).to_s + "*/*/"
            twt_root = Rails.root.join(TWT_TMP_DIR_PATH).to_s + "*/*/"
            STDERR.puts %![get_pic_filelist] "#{TWT_TMP_DIR_PATH_A}"\ttwt_root="#{twt_root}"!

            dirpath = get_dir_path_by_twtid(twt_root, twtid)
            path_list << UrlTxtReader::get_path_list(dirpath)
        elsif Dir.exist?(TWT_TMP_DIR_PATH)
            twt_root = Rails.root.join(TWT_TMP_DIR_PATH).to_s + "*/"
            STDERR.puts %![get_pic_filelist] "#{TWT_TMP_DIR_PATH}"\ttwt_root="#{twt_root}"!

            dirpath = get_dir_path_by_twtid(twt_root, twtid)
            path_list << UrlTxtReader::get_path_list(dirpath)
        else
            STDERR.puts %![get_pic_filelist] どっちもない:"#{TWT_TMP_DIR_PATH_A}"/"#{TWT_TMP_DIR_PATH}"!
        end

        path_list.flatten.sort.reverse
    end

    def self.get_twt_path_from_dirlist(twtid)
        path = ""
        unless File.exist? TWT_DIRLIST_TXT_PATH
            STDERR.puts %!ファイルがない:"#{TWT_DIRLIST_TXT_PATH}"!
            return path
        end

        txtpath = Rails.root.join(TWT_DIRLIST_TXT_PATH).to_s
        File.open(txtpath) { |file|
            rgx = %r!#{TWT_ARCHIVE_DIR_PATH}\/.\/#{twtid.downcase}\b!
            STDERR.puts %![get_twt_path_from_dirlist] rgx="#{rgx}"!
            while line = file.gets
                line.chomp!
                if line.downcase =~ rgx
                    path << line
                    STDERR.puts %!hit:"#{line}"!
                    break
                end
            end
        }
        path
    end

    def self.user_path_list(target_dir)
        path_list = []

        if target_dir == "new"
            path_list << Util::glob(TWT_CURRENT_DIR_PATH)
        elsif target_dir == "old"
            path_list << Util::glob("#{TWT_ARCHIVE_DIR_PATH}/", "*/*")
        else
            path_list << Util::glob(TWT_CURRENT_DIR_PATH)
            path_list << Util::glob("#{TWT_ARCHIVE_DIR_PATH}/", "*/*")
        end

        STDERR.puts %!path_list=#{path_list.size}!

        path_list
    end

    def self.twt_user_list(target_dir)
        total_file_num = 0
        path_list = user_path_list(target_dir)
        artist_hash = {}
        i = 0
        path_list.flatten.each do |path|
            i += 1
            if i % 100 == 0
                STDERR.puts "[#{i}] #{path}\t#{total_file_num}"
            elsif i % 5 == 0
                STDERR.print "."
            end

            fnum = set_twt_user(artist_hash, path)
            total_file_num += fnum
        end
        STDERR.puts %![#{i}] \t#{total_file_num}!

        #artist_hash.sort_by{|s| [s[0].downcase, s[0]]}.to_h
        artist_hash.sort_by{|_, v| v.ctime}.to_h
    end

    def self.set_twt_user(artist_hash, path)
        num_files = 0
        dirname = File.basename path
        if dirname =~ /(\w+)\s*(.*)/
            twtid = $1
            id = twtid.downcase
            name = $2.strip

            if artist_hash.include? id
                STDERR.puts %!+:@#{id}!
                artist_hash[id].append_path(path)
            else
                #STDERR.puts %!\!:@#{id}!
                #artist_hash[id] = TwtArtist.new(id, name, path)
                artist_hash[id] = TwtArtist.new(twtid, name, path)
                artist_hash[id].set_filenum

                num_files = artist_hash[id].num_of_files
            end
        else
            msg = %!invalid format:"#{path}" (#{__FILE__}:#{__LINE__})!
            Rails.logger.warn(msg)
        end
        num_files
    end

    def self.get_twtid_list(path_list)
        id_list = {}
        path_list.flatten.each do |path|
            if FileTest.file? path
                STDERR.puts %!not direcotry. "#{path}"!
                next
            end

            dirname = File.basename path
            if dirname =~ /^(\w+)/
                #TODO:同じIDが複数あったときの対応
                twtid = $1
                id_list[twtid] = path
            else
                STDERR.puts %!invalid format:"#{dirname}"\t"#{path}"\t(#{__FILE__}:#{__LINE__})!
            end
        end
        id_list
    end

    def self.archive_check()
        path_list = []
        path_list << Util::glob("#{TWT_ARCHIVE_DIR_PATH}/", "*/*")
        
        twtid_list = get_twtid_list(path_list.flatten)
        twtid_list.each do |twtid, path|

            twt = Twitter.find_by_twtid_ignore_case(twtid)
            if twt
            else
                STDERR.puts %!unknonw id:"#{twtid}"|"#{path}"!
            end
        end
    end

    def self.search_new_screen_name_from_txt(unknown_screen_names, dirname)

        if dirname =~ /^(\w+)/
            sname = $1.downcase
        end

        STDERR.puts %!"#{dirname}(#{sname})"!

        if sname == nil or sname.size == 1
            return []
        end

        results = []
        unknown_screen_names.each do |screen_name|
            if screen_name.downcase.include? sname
                results << screen_name
            end
        end

        #STDERR.puts %!"#{__LINE__}:\t#{dirname}"\t"#{sname}"\t#{results.size}!

        results
    end

    def self.filename_str(screen_name, tweet_id, p_number=0)
        "#{screen_name} #{tweet_id} #{p_number} "
    end

    def self.sp_dirs_group(sp_dirs, to_be_obtain_list)
        sp_dirs.group_by {|x| x.group_key(to_be_obtain_list)}.sort_by {|k,v| k}.to_h
    end

    def self.parse_dirname(dirpath)
        #dirname = File.basename(dirpath).gsub(/ +/, "_")
        dirname = File.basename(dirpath)
        if dirname =~ TWT_AT_SCREEN_NAME_RGX
            screen_name = $1
            twt = Twitter.find_by_twtid_ignore_case(screen_name)

            path_list = UrlTxtReader::get_path_list(dirpath)
            if path_list.presence
                latest_file = path_list.last
                sp_datetime = Twt::get_sp_datetime_from_filename(File.basename latest_file)
                latest_date = sp_datetime
                file_cnt = path_list.size
            else
                file_cnt = 0
            end
        else
            screen_name = ""
        end
        
        SpDir.new(dirpath, dirname, screen_name, twt, latest_date, false, file_cnt)
    end

    def self.sp_dirs()
        path_list = Util::glob("#{TWT_SP_DIR_PATH}")
        tmp = path_list.map {|path| parse_dirname path}

        chk_screen_name_list = Util::checking_screen_names.sort.uniq
        #STDERR.puts chk_screen_name_list

        tmp.map {|x| x.sp_chk = true if chk_screen_name_list.include? x.screen_name}
        STDERR.puts %!sp_dirs:#{tmp.size}!

        tmp.sort_by {|x|
            if x.twt
                x.twt.last_access_datetime
            else
                Time.now
            end
        }
    end

    def self.result_sp_chk(chk_screen_name_list, done_list)
        STDERR.puts %![#{chk_screen_name_list}.size] #{chk_screen_name_list}!

        chk_screen_name_list.delete_if {|x| done_list.include? x}
        STDERR.puts %![#{chk_screen_name_list}.size] #{chk_screen_name_list}!
        
        chk_screen_name_list
    end

    def self.get_sp_path(twtid)
        paths = get_sp_paths(twtid)
        if paths.size > 0
            path = paths.first 
        else
            path = nil
        end
        STDERR.puts %!twtid=@#{twtid}, path="#{path}"!
        path
    end

    def self.get_sp_paths(twtid, sp_dir_path=TWT_SP_DIR_PATH)
        target_path = []
        base_path = UrlTxtReader::public_path(sp_dir_path) + "*/"
        Dir.glob(base_path).each do |path|
            if File.basename(path) =~ TWT_AT_SCREEN_NAME_RGX
                id = $1
                #STDERR.puts %!"#{path}", "#{id}"!
                if twtid == id
                    target_path << path
                end
            end
        end
        STDERR.puts %!twtid=@#{twtid}, base_path="#{base_path}", target_path="#{target_path.size}"!
        target_path
    end

    def self.get_sp_pic_filelist(target_path)
        if target_path
            path_list = UrlTxtReader::get_path_list(target_path)
        end
        STDERR.puts %!twtid="#{twtid}", target_path="#{target_path}", #{path_list.size if path_list}!
        path_list
    end

    def self.sp_datetime_str_to_datetime(datetime_str)
        Util::string_to_datetime(datetime_str).in_time_zone('Tokyo')
    end

    def self.get_sp_datetime_from_filepath(filepath)
        datetime = get_sp_datetime_from_filename File.basename filepath
        if datetime
            datetime
        else
            Util::mtime filepath
        end
    end

    def self.get_sp_datetime_from_filename(filename)
        if filename =~ TWT_SP_FILENAME_RGX
            datetime_str = $1
            datetime = sp_datetime_str_to_datetime(datetime_str)
            #STDERR.puts %!"#{filename}" => "#{datetime}"xx!
        else
            datetime = nil
        end
        datetime
    end

    def self.get_sp_tweet_id_from_filename(filename)
        datetime = get_sp_datetime_from_filename(filename)
        time2tweet_id(datetime)
    end

    def self.get_sp_tweet_id_from_filepath(fpath)
        filename = File.basename(fpath)
        get_sp_tweet_id_from_filename(filename)
    end
    
    def self.get_tweet_info_from_path(path)
        path_list = UrlTxtReader::get_path_list(path)
        if path_list and path_list.size > 0
            path_list = path_list.sort
            fpath_last = path_list.last
            fpath_first = path_list.first
            tweet_id = get_sp_tweet_id_from_filepath(fpath_last)
        end
        [tweet_id, fpath_last, fpath_first]
    end

    def self.sp_tweet_id_with_comma(twtid)
        dirpath = Twt::get_sp_path(twtid)
        if dirpath
            tinfo = Twt::get_tweet_info_from_path(dirpath)
            puts %!sp_tweet_id_with_comma:"#{}"!
            Twt::tweet_id_with_comma tinfo[0]
        else
            nil
        end
    end

    def self.get_sp_pic_filelist_both_by_twtid(twtid)
        l1 = get_sp_pic_filelist_by_twtid(twtid)
        l2 = get_sp_pic_filelist2_by_twtid(twtid)
        [l1, l2].flatten.compact
    end

    def self.get_sp_pic_filelist_by_twtid(twtid)
        dirpath = Twt::get_sp_path(twtid)
        if dirpath
            path_list = UrlTxtReader::get_path_list(dirpath)
        end

        if path_list.presence
            #path_list.sort_by {|path| Twt::get_sp_datetime_from_filepath(path)}
            #path_list.sort_by {|path| path}
            path_list.sort_by {|path| Twt::get_timestamp_from_filepath path}
        else
            nil
        end
    end

    def self.get_sp_pic_filelist2_by_twtid(twtid)
        pahtlist = []
        dirpaths = Twt::get_sp_paths(twtid, TWT_SP_DIR2_PATH)
        dirpaths.each do |dirpath|
            pahtlist << UrlTxtReader::get_path_list(dirpath)
        end

        pahtlist.flatten.sort_by {|path| Twt::get_timestamp_from_filepath path}
    end

    def self.find_pics_by_datetime(pic_list, tweet_id, screen_name, seconds)
        results = []
        datetime_t = get_timestamp tweet_id

        (pic_list||[]).each do |path|
            #datetime_m = Twt::get_timestamp_from_filepath path
            tweet_id, _, media_id, _ = TweetInfo::get_tweet_info_ex(File.basename path)
            if media_id == nil
                # ファイル名にtweet idが含まれる場合は対象外
                next
            end
            datetime_m = get_timestamp(tweet_id)

            #STDERR.puts %!#{seconds}s #{datetime_t.to_f - datetime_m.to_f}\t"#{path}"\t#{datetime_t} <=> #{datetime_m}!
            if Util::within_last_n_seconds?(datetime_t, datetime_m, seconds)
                twt_pic_file = TwtPicFile.new(path: path, timestamp: datetime_m)
                results << twt_pic_file
            end
        end

        if screen_name.presence
            filelist2 = Twt::get_sp_pic_filelist_both_by_twtid(screen_name)
            filelist2.each do |path|
                datetime_m = Twt::get_timestamp_from_filepath path
                if Util::within_last_n_seconds?(datetime_t, datetime_m, seconds)
                    twt_pic_file = TwtPicFile.new(path: path, timestamp: datetime_m)
                    results << twt_pic_file
                end
            end
        end

        results.sort.reverse
    end

    def self.find_pics(pic_list, filename, screen_name)
        filenames = filename.split("/").map {|x| Util::basename_without_extname(x)}
        results = []
        (pic_list||[]).each do |path|
            #if File.basename(path).include? filename
            if Util::str_contains_any? File.basename(path), filenames
                results << path
            else
            end
        end

        filelist2 = Twt::get_sp_pic_filelist_both_by_twtid(screen_name)
        filelist2.each do |path|
            #if File.basename(path).include? filename
            if Util::str_contains_any? File.basename(path), filenames
                results << path
            else
            end
        end

        STDERR.puts %!#{__LINE__}:#{pic_list.size}\t"#{filenames}"\t"#{screen_name}"!

        results
    end

    def self.twt_user_infos()
        path_list = []
        path_list << Util::glob(TWT_CURRENT_DIR_PATH)

        artist_hash = {}

        twtid_list = get_twtid_list(path_list.flatten)
        twtid_list.each do |twtid, path|
            twt = Twitter.find_by_twtid_ignore_case(twtid)
            if twt.presence and (twt.rating != nil and twt.rating != 0)
                #puts %!known @#{twtid}!
                next
            end

            artist_hash[twtid] = TwtArtist.new(twtid, "", path)
            artist_hash[twtid].set_filenum
        end

        artist_hash.sort_by{|_, v| -v.num_of_files}.to_h
    end

    def self.user_exist?(twtid)
        path_list = Util::glob(TWT_CURRENT_DIR_PATH)
        list = path_list.map {|x| File.basename(x).downcase}
        return list.include? twtid.downcase
    end

    def self.twt_user_url(screen_name)
        %!#{TWT_HTTP_URL}/#{screen_name}!
    end

    def self.twt_user_media_url(screen_name)
        twt_user_url screen_name
    end

    def self.twt_user_photo_url(screen_name)
        %!#{TWT_HTTP_URL}/#{screen_name}/media?filter=photo!
    end

    def self.twt_tweet_url(screen_name, tweet_id)
        %!#{TWT_HTTP_URL}/#{screen_name}/status/#{tweet_id}!
    end

    def self.twt_tweet_url_dev(tweet_id)
        #twt_tweet_url(TWT_USER_DEV, tweet_id)
        twt_tweet_url_i(tweet_id)
    end

    def self.twt_tweet_url_i(tweet_id)
        twt_tweet_url(TWT_USER_I, tweet_id)
    end

    def self.time_str(time)
        fmt = "%Y-%m-%d_%H:%M:%S_JST"
        time.strftime(fmt)
    end

    def self.twt_img_search_str(screen_name, date_since, date_until)
        #STDERR.puts %!@#{screen_name}\t#{date_since}\t#{date_until}!
        ary = []

        ary << "from:#{screen_name}"

        filter = "images"
        ary << "filter:#{filter}"

        if date_since
            since_s = time_str(date_since - 10)
            ary << "since:#{since_s}"
        end

        if date_until
            until_s = time_str(date_until + 10)
            ary << "until:#{until_s}"
        end

        ary.join(" ")
    end

    def self.search_tweet_ex(screen_name, search_tweet_id)
        twt_pic_path_list = Twt::get_pic_filelist(screen_name)
        # if twt_pic_path_list.size > 10
        #     twt_pic_path_list = twt_pic_path_list.first(10)
        # end
        search_tweet(twt_pic_path_list, search_tweet_id)
    end

    def self.search_tweet(twt_pic_path_list, search_tweet_id)
        if search_tweet_id == nil
            STDERR.puts %![search_tweet]:"#{search_tweet_id}"!
        end

        paths = []

        twt_pic_path_list.each do |x|
            tweet_id = TweetInfo::get_tweet_id_from_filepath(x)
            if tweet_id == search_tweet_id
                paths << x
            end
        end

        paths
    end

    #状況コード例備考標準的な比較date == datetime.to_date
    #最も安全で確実スッキリ書きたいdate === datetime左側に Date を置く必要あり
    #Rails環境datetime.to_date == dateタイムゾーンの扱いに注意

    def self.search_tweet_by_date(twt_pic_path_list, date)
        paths = []
        twt_pic_path_list.each do |x|
            tweet_id = TweetInfo::get_tweet_id_from_filepath(x)
            ts = get_timestamp(tweet_id)

            if ts.to_date == date
                paths << x
            end
        end
        paths
    end

    def self.db_update_new_user(key, val)
        #STDERR.puts %![db_update_new_user] @#{key}!
        pic_path_list = val.twt_pic_path_list
        if pic_path_list.size == 0
            STDERR.puts %!ファイルなし: @#{key}!
            return
        end

        twt_params = {}
        twt_params[:twtid] = val.twt_id
        twt_params[:last_dl_datetime] = val.ctime
        twt_params[:last_access_datetime] = val.ctime
        twt_params[:last_post_datetime] = val.last_post_datetime(pic_path_list)

        twt_params[:latest_tweet_id] = val.get_last_post_tweet_id(pic_path_list)
        twt_params[:oldest_tweet_id] = val.get_oldest_post_tweet_id(pic_path_list)

        twt_params[:filenum] = val.num_of_files
        twt_params[:recent_filenum] = val.num_of_files
        twt_params[:update_frequency] = val.calc_freq(pic_path_list)
        twt_params[:filesize] = calc_filesize_avg(pic_path_list)
        #STDERR.puts %!avg = #{calc_filesize_avg(pic_path_list)}!
        
        pxv = Artist.find_by_twtid_ignore_case(val.twt_id)
        if pxv
            twt_params[:pxvid] = pxv.pxvid
        end
        
        old_twt = Twitter.find_by(new_twtid: val.twt_id)
        if old_twt
            twt_params[:old_twtid] = old_twt.twtid
        end

        msg = %!新規登録アカウント => "@#{key} => #{twt_params}"!
        Rails.logger.info(msg)

        twt = Twitter.new(twt_params)
        twt.save
    end

    def self.db_update_user_update(key, val, twt)
        #STDERR.puts %![db_update_user_update] @#{key}!

        pic_path_list = val.twt_pic_path_list
        twt_params = {}

        latest_post_dt = val.last_post_datetime(pic_path_list)
        last_post_datetime = Time.at(latest_post_dt.to_i)
        #STDERR.puts %!#{latest_post_dt}\t#{last_post_datetime}!

        if twt.last_post_datetime.presence
            #p twt.last_post_datetime
            #p last_post_datetime
            #puts %!i=#{twt.last_post_datetime.to_i}, class=#{twt.last_post_datetime.class}!
            #puts %!i=#{last_post_datetime.to_i}, class=#{last_post_datetime.class}!
            if last_post_datetime.after? (twt.last_post_datetime)
                #puts %!update[last_post_datetime]:"#{pic_path_list[0]}"\told="#{twt.last_post_datetime}",new="#{last_post_datetime}"!
                twt_params[:last_post_datetime] = last_post_datetime
            else
                #更新しない
                #STDERR.puts %![no update] "#{key}":"#{twt.last_post_datetime}":"#{last_post_datetime}"!
                
                #######################
                ##### 
                ######################
                #?????return
            end
        else
            STDERR.puts %!update(new):"#{pic_path_list[0]}"\t=>"#{last_post_datetime}"!
            twt_params[:last_post_datetime] = last_post_datetime
        end

        if twt.last_dl_datetime.presence
            if twt.last_dl_datetime < val.ctime
                twt_params[:last_dl_datetime] = val.ctime
            end
        else
            twt_params[:last_dl_datetime] = val.ctime
        end

        last_post_tweet_id = val.get_last_post_tweet_id(pic_path_list)
        if twt.latest_tweet_id.presence
            if twt.latest_tweet_id < last_post_tweet_id
                twt_params[:latest_tweet_id] = last_post_tweet_id
            end
        else
            twt_params[:latest_tweet_id] = last_post_tweet_id
        end
        #if twt_params[:latest_tweet_id]
        #    STDERR.puts %!"#{twt.latest_tweet_id}" => "#{twt_params[:latest_tweet_id]}"!
        #end

        oldest_post_tweet_id = val.get_oldest_post_tweet_id(pic_path_list)
        if twt.oldest_tweet_id.presence
            if twt.oldest_tweet_id > oldest_post_tweet_id
                twt_params[:oldest_tweet_id] = oldest_post_tweet_id
            end
        else
            twt_params[:oldest_tweet_id] = oldest_post_tweet_id
        end
        #if twt_params[:oldest_tweet_id]
        #    STDERR.puts %!"#{twt.oldest_tweet_id}" => "#{twt_params[:oldest_tweet_id]}"!
        #end

        if twt.filenum == nil or twt.filenum < val.num_of_files
            twt_params[:filenum] = val.num_of_files
        else
            #あほかtwt_params[:filenum] = 
        end

        if twt.recent_filenum == nil or twt.recent_filenum < val.num_of_files
            twt_params[:recent_filenum] = val.num_of_files
        end

        if twt.update_frequency == nil #or pic_path_list.size > 10
            update_frequency = val.calc_freq(pic_path_list)
            twt_params[:update_frequency] = update_frequency
            msg = %!(@#{key}) update_frequency:"#{twt.update_frequency}" => "#{update_frequency}"!
            Rails.logger.info(msg)
        end

        if twt_params.size == 1 and twt_params[:last_dl_datetime]
            #log吐かない
        elsif twt_params.size > 0
            msg = %!更新内容 => #{twt_params} @#{key}(#{twt.twtname})!
            Rails.logger.info(msg)

            #twt.update(twt_params)
        end

        twt.update(twt_params)
    end

    def self.db_update_by_newdir()
        twt_id_list = twt_user_list("new")

        STDERR.puts %!db_update_by_newdir():\tsize=#{twt_id_list.size}!
        twt_id_list.each do |key, val|
            # if  #key == "" #keyは小文字
            #     STDERR.puts %!#{key}\t#{val}!
            # else
            #     next
            # end
            twt = Twitter.find_by_twtid_ignore_case(key)
            if twt == nil
                # 新規追加
                db_update_new_user(key, val)
            else
                db_update_user_update(key, val, twt)
            end
        end
    end

    def self.db_update_dup_files_current_all()
        dir_path = TWT_CURRENT_DIR_PATH
        pic_list = UrlTxtReader::get_path_list(dir_path)

        #TODO:???未実装???
    end

    def self.update_tweet_records_by_fs()
        tweet_list = TweetList.new

        dir_path = TWT_CURRENT_DIR_PATH
        pic_list = UrlTxtReader::get_path_list(dir_path)

        r_cnt = 0

        STDERR.puts %!update_tweet_records_by_fs():#{pic_list.size}!
        pic_list.each do |path|
            tweet_id, pic_no = get_tweet_info_from_filepath(path)
            tweet_rcd = Tweet.find_by(tweet_id: tweet_id)
            if tweet_rcd
                # DBに登録済み
                #遅くなるので出さない STDERR.puts %!登録済み => #{tweet_id}\t##{pic_no}\t"#{path}"!
            else
                if tweet_list.tweet_id_exist? tweet_id
                    # DBに登録
                    twt_screen_name = Util.parent_dirname path
                    Tweet::create_record(twt_screen_name, tweet_id, Tweet::StatusEnum::SAVED, pic_no)
                    r_cnt += 1
                    STDERR.puts %!@#{twt_screen_name}\t#{tweet_id}\t##{pic_no}\t"#{path}"!
                end
            end
        end

        msg = %!新規登録:#{r_cnt}件!
        Rails.logger.info(msg)

        [pic_list, tweet_list]
    end

    def self.get_hash_val_hash(pic_list)
        dup_sizes_hash = Util::find_duplicate_sizes(pic_list)
        paths = dup_sizes_hash.values.flatten
        msg = %!#{__method__}:#{pic_list.size} => 同一サイズ=#{paths.size}!
        Rails.logger.info(msg)

        hash_hash = Hash.new { |h, k| h[k] = [] }
        i = 0
        paths.each do |path|
            hash_val = Util::file_hash path
            filesize = FileTest.size(path)
            hash_hash[[hash_val, filesize]] << path

            i += 1
            if i % 100 == 0
                print "."
            end
            if i % 1000 == 0
                puts i
            end
        end
        puts ""

        hash_hash
    end

    def self.get_dup_tweet_list(v, screen_name_arg)
        dup_tweet_list = []
        tweet_id_hash = {}

        v.each do |path|
            tweet_id, pic_no = get_tweet_info_from_filepath(path)
            if tweet_id_hash.has_key? tweet_id
                # 同一のTweet idの場合は単純に同じツイートを多重で保存しただけとして記録しない
                puts %!重複DL(DLミス[同一ID]):"#{path}"!
                next
            end
            tweet_id_hash[tweet_id] = true

            if screen_name_arg.presence
                dirname = screen_name_arg
            else
                # BUG:
                dirname = File.basename(File.dirname path)
            end

            puts %!@#{dirname}:#{tweet_id}:#{pic_no} "#{path}"!
            dup_tweet_list << [dirname, tweet_id, pic_no]
        end

        dup_tweet_list
    end

    def self.create_dup_tweet_record(dup_tweet_list, db_update)
        sorted_dup_tweet_list = dup_tweet_list.sort_by {|x| x[1]}
        src_tweet = sorted_dup_tweet_list[0]
        dup_tweet_list2 = sorted_dup_tweet_list[1..-1]
        dup_tweet_list2.each do |x|
            twt_screen_name, tweet_id, pic_no = x
            tweet_rcd = Tweet.find_by(tweet_id: tweet_id)
            if tweet_rcd == nil
                if db_update

                    remarks = %!重複元=#{src_tweet[1]}/#{src_tweet[2]}@#{src_tweet[0]}!
                    Tweet::create_record(twt_screen_name, tweet_id, Tweet::StatusEnum::DUPLICATE, pic_no, remarks)
                else
                    puts %!同一のファイルです:#{tweet_id}-#{pic_no}(@#{twt_screen_name})!
                end
            else
                puts %!すでに登録済みです:@#{twt_screen_name}:#{tweet_id}:#{pic_no}/#{tweet_rcd}"!
                if db_update
                    #Tweet::update_tweet_record(tweet_rcd, tweet_id, status: Tweet::StatusEnum::DUPLICATE, rating: nil, remarks: nil)
                end
            end
        end
    end

    def self.check_seq(pic_list)
        list = []
        pic_list.each do |x|
            t_info = x[2]
            tweet_id = t_info[0]
            list << tweet_id
        end
        twt_id_list = list.uniq.sort
=begin
         count_h = twt_id_list.map {|x| Twt::get_timestamp(x).to_date}.tally
         count_h.each do |k,v|
            STDERR.puts %!#{k}:#{v}!
         end
=end
        hash = Hash.new { |h, k| h[k] = [] }
        twt_id_list.each do |x|
            ts = Twt::get_timestamp(x)
            hash[ts.to_date] << [x, ts]
        end

         missing_dates = Util::find_missing_dates(hash.keys)
         missing_dates.each do |v|
            #STDERR.puts %!#{v}!
         end
    end

    def self.db_update_dup_files(pic_list, screen_name_arg="", db_update=true)
        msg = %!### 重複チェック ### ===>!
        Rails.logger.info(msg)
        msg = %!(#{__FILE__}:#{__LINE__}) #{__method__}():n=#{pic_list.size}!
        Rails.logger.info(msg)

        dup_path_list = []
        hash_hash = get_hash_val_hash(pic_list)
        hash_hash.each do |k, v|
            if v.size < 2
                #重複してないので次へ
                next
            end

            dup_path_list << v

            hash_val = k[0]
            filesize = k[1]

            puts
            puts "#" * 100
            puts "key=#{hash_val}/filesize=#{filesize}"
            puts "#" * 100

            dup_tweet_list = get_dup_tweet_list(v, screen_name_arg)
            puts ""

            scrn_names = dup_tweet_list.map {|x| x[0]}
            if scrn_names.uniq.size != 1
                msg = %!異なるスクリーンネームに保存されているファイルがあります:#{scrn_names.uniq}!
                Rails.logger.warn(msg)
            end

            create_dup_tweet_record(dup_tweet_list, db_update)
        end
        dup_path_list.flatten
    end

    def self.get_tweet_info_from_filepath(filepath)
        fn = File.basename filepath
        get_tweet_info(fn)
    end

    def self.sort_by_tweet_id(pic_path_list)
        pic_path_list.sort_by {|x| [Twt::twt_path_str(x)]}.reverse
    end

    def self.get_tweet_info(filename)
        TweetInfo::get_tweet_info(filename)
    end

    def self.get_timestamp_from_filepath(filepath)
        tweet_id, _ = TweetInfo::get_tweet_info_from_filepath(filepath)
        get_timestamp(tweet_id)
    end

    TW_EPOCH = 1288834974657  # 単位：ミリ秒
    def self.get_timestamp(tweet_id)
        timestamp = Time.at(((tweet_id >> 22) + TW_EPOCH) / 1000.0)
    end

    def self.time2tweet_id(time)
        (time.to_f * 1000 - TW_EPOCH).to_i << 22
    end

    def self.timestamp_str(tweet_id)
        ts = get_timestamp(tweet_id)
        #ts.strftime("%Y-%m-%d %H:%M:%S.%L %Z")
        ts.strftime("%Y-%m-%d %H:%M")
    end

    def self.date_info(tweet_id)
        ts = get_timestamp(tweet_id)
        %!#{Util::get_date_info(ts)}[#{}]!
    end

    def self.mtime_string(path)
        fullpath = Util::get_public_path(path)
        mtime = File::mtime(fullpath)
        #mtime = mtime.change(hour: 0, min: 0, sec: 0)
        mtime = mtime.change(hour: 0)

        tweet_id2 = time2tweet_id(mtime)
        twt_id_str = tweet_id_with_comma(tweet_id2)

        date_str = %![#{mtime.strftime("%Y-%m-%d %H:%M")}]!

        [date_str, twt_id_str]
    end

    def self.twt_path_str(path)
        fn = File.basename path
        tweet_id, pic_no = TweetInfo::get_tweet_info(fn)

        if tweet_id == 0
            if fn =~ TWT_SP_FILENAME_RGX
                datetime = sp_datetime_str_to_datetime($1)
                tweet_id2 = time2tweet_id(datetime)
                twt_id_str = tweet_id_with_comma(tweet_id2)
                date_str = %![#{datetime.strftime("%Y-%m-%d %H:%M")}]!
            else
                date_str, twt_id_str = mtime_string path
            end
            STDERR.puts %!"#{path}"\t#{twt_id_str}!
        else
            #STDERR.puts %!"#{path}"\t#{tweet_id}! if tweet_id == nil
            twt_id_str = tweet_id_with_comma(tweet_id)
            ul_datestr = timestamp_str(tweet_id)
            date_str = %!【#{ul_datestr}】!
        end
        %!#{date_str}<#{twt_id_str}>#{sprintf("%3d" ,TWT_PIC_N_MAX - pic_no)}[#{fn})(#{File.dirname path}]!
    end

    def self.tweet_id_with_comma(tweet_id)
        tweet_id.to_s.reverse.gsub(/\d{3}/, '\0,').reverse
    end

    def self.get_time_ex(filepath)
        time = get_time_from_path(filepath)
        if time
            time
        else
            #fullpath = Util::get_public_path(filepath)
            #File::mtime(fullpath)
            nil
        end
    end
    
    def self.get_time_from_path(filepath)
        if filepath == nil
            STDERR.puts %!"[get_time_from_path]err:#{filepath}"! #nilがでるだけ...TODO:コールスタック取ってくる
            return nil
        end

        tweet_id = TweetInfo::get_tweet_id_from_filepath(filepath)
        if tweet_id == 0
            #STDERR.puts %!#{tweet_id}:#{time}\t"#{filepath}"!
            time = nil
        else
            time = get_timestamp(tweet_id)
        end
        time
    end

    def self.calc_filesize_avg(pic_path_list)
        work_list = pic_path_list.last(FILESIZE_SAMPLE_N)

        fsize_list = []
        work_list.each do |fpath|
            phys_path = Util::get_public_path(fpath)
            fsize = FileTest.size(phys_path)
            #STDERR.puts %!"#{fpath}" = #{fsize}!
            fsize_list << fsize
        end

        avg = fsize_list.sum / fsize_list.size
        avg
    end

    CALC_FREQ_DAY_NUM = 30
    CALC_FREQ_UNIT = 100

    # pic_path_listはソートされている必要がある（新しい順）
    def self.calc_freq(pic_path_list, calc_freq_day_num=CALC_FREQ_DAY_NUM)
        if pic_path_list == nil or pic_path_list.size == 0
            return 0
        end
        #latest_time = get_time_from_path(pic_path_list[0])
        latest_time = nil
        pic_path_list.each do |path|
            latest_time = get_time_from_path(path)
            if latest_time
                break
            end
        end

        return 0 unless latest_time

        days = 1
        cnt = 0
        pic_path_list.each do |path|
            #post_time = get_time_from_path(path)
            post_time = get_time_ex(path)
            unless post_time
                next
            end
            
            #puts time.to_date
            tmp_days =  (latest_time.to_date - post_time.to_date).to_i + 1
            if tmp_days >= calc_freq_day_num
                break
            end
            days = tmp_days
            cnt += 1
            #puts %!#{cnt}:#{days}<#{post_time.strftime("%Y-%m-%d %H:%M")}>:[#{path}]!
        end
        if cnt == 1 and days == 1
            point = (cnt * CALC_FREQ_UNIT / calc_freq_day_num)
        else
            point = (cnt * CALC_FREQ_UNIT / days)
            #puts %!calc_freq_day_num=#{calc_freq_day_num} : point=#{point} <= cnt=#{cnt}, days=#{days}, 最新：#{latest_time.to_date}!
        end
        point
    end

    StructFreq = Struct.new(:d90, :d30, :d15, :avg)

    def self.freq(pl)
        freq_90d = Twt::calc_freq(pl, 90)
        freq_30d = Twt::calc_freq(pl, 30)
        freq_15d = Twt::calc_freq(pl, 15)
        #ary = [freq_90d, freq_30d, freq_15d]
        ary = [freq_90d] + [freq_30d] * 2 + [freq_15d] * 3
        avg = ary.sum / ary.size
        StructFreq.new(freq_90d, freq_30d, freq_15d, avg)
    end

    def self.multi_image_post_ratio(tweet_id_list)
        ratio = Util::duplicate_value_ratio tweet_id_list
        #STDERR.puts %!#{tweet_id_list}%!
        #STDERR.puts %!#{tweet_id_list.size}:ratio=#{ratio}%!
        ratio
    end

    def self.image_num_a_post(tweet_id_list)
        hash = {}#Hash.new {|h, k| h[k] = []}

        #tweet_id_list.first(100).each do |x|
        tweet_id_list.each do |x|
            #tweet_id, pic_no = x
            tweet_id = x
            #if tweet_id == 0
            #    next
            #end
            
            if hash.has_key?(tweet_id)
                hash[tweet_id] += 1
            else
                hash[tweet_id] = 1
            end
        end
        #STDERR.puts %!#{hash}!

        #hash.each {|k,v| STDERR.puts %!#{v}(#{k})! if v > 4}

        #v = hash.values.map {|n| n > 4 ? 4 : n}
        # 1投稿にn枚以上は異常なので無視する
        n = TWT_PIC_N_MAX
        v = hash.values.select {|x| x <= n}

        if v.size > 0
            STDERR.puts %!sum=#{v.sum} size=#{v.size} #{tweet_id_list[0]},#{tweet_id_list[1]}!
            n = 5
            ((v.sum * 10 / v.size) + n) / 10
        else
            0
        end
    end

    def self.get_screen_name(str)
        if str =~ TWT_URL_SCREEN_NAME_RGX
            screen_name = $1
        elsif str =~ /^@(\w+)/ #/(\w+)/ではだめ？？？
            result = $1
            screen_name = result
        elsif str =~ /(\w+)/
            result = $1
            if result != str
                screen_name = result
            else
                screen_name = str
            end
        else
            screen_name = str
        end

        if str != screen_name
            STDERR.puts %![LOG]変更あり "#{screen_name}" <= "#{str}"!
        end

        return screen_name
    end

    def self.sanitize_filename(filename)
        # 禁止文字とその代替全角文字のマッピング
        # 必要に応じて、他の文字もここに追加してください
        replacements = {
            "/" => "／",
            "?" => "？",
            "\\" => "＼",
            ":" => "：",
            "*" => "＊",
            "\"" => "”",
            "<" => "＜",
            ">" => "＞",
            "|" => "｜"
        }

        sanitized_name = filename.dup # 元の文字列を変更しないために複製

        replacements.each do |forbidden_char, replacement_char|
            sanitized_name.gsub!(forbidden_char, replacement_char)
        end

        sanitized_name
    end

    def self.get_pic_info_path_list()
        base_path = UrlTxtReader::public_path(TWT_CURRENT_DIR_PATH)
        rg_filename = %r%!pic_infos!.*\.tsv%

        STDERR.puts %!"#{base_path}"/"#{rg_filename}"!

        path_list = []
        Dir.glob(base_path + "*") do |path|
            if path =~ rg_filename
                path_list << path
                #break
            else
           end
        end
        path_list
    end

    def self.get_pic_infos(path_list, scrn_name=nil)

        exist_chk = false
        twtdirs = TwtDirs.new
        hash = Hash.new { |h, k| h[k] = [] }
        path_list.each do |fpath|
            STDERR.puts %!get_pic_infos:=== "#{fpath}" ===>!
            tsv = CSV.read(fpath, headers: false, col_sep: "\t")
            tsv.each do |row|
                path = row[0]
                screen_name = Util::parent_dirname(path) #BUG:階層が深いとだめ

                if scrn_name and screen_name != scrn_name
                    next
                end

                if exist_chk
                    # TODO:毎回チェックするのは無駄
                    user_exist = twtdirs.user_exist?(screen_name)
                    if user_exist
                    else
                        next
                    end
                end

                #TODO: 1pixelあたりのバイトサイズ計算
                
                picpath = row[0]
                filesize = row[1].to_i
                width = row[2].to_i
                height = row[3].to_i
                hash_val = row[4]

                #tinfo = get_tweet_info_from_filepath(path)
                #STDERR.puts %!@#{screen_name} #{tinfo}!
                hash[screen_name] << filesize
            end
        end

        STDERR.puts %!get_pic_infos: size=#{hash.size}!

        hash
    end

    @@hoge = nil #controllerからだと毎回初期化される？？？よくわからん。DBに保存しないとだめぽい

    def self.get_pic_infos_ex()

        if @@hoge == nil or @@hoge.size == 0
            @@hoge = init_pic_infos
        else
            STDERR.puts "get_pic_infos_ex(): #{@@hoge.size}"
        end
        @@hoge
    end

    def self.init_pic_infos()
        STDERR.puts "init_pic_infos()"
        path_list = get_pic_info_path_list
        if path_list.size == 0
            STDERR.puts %!list size == 0!
        end

        hash = get_pic_infos(path_list)
        hash
    end

    Tmp_struct = Struct.new(:avg, :max, :min, :cnt)

    def self.map_pic_infos(hash, threshold_kb)

        hash2 = hash.select {|k, v|
            v.size > 0#5#30
        }.map {|k,v|
            tmp_v = v.last(FILESIZE_SAMPLE_N)
            [
                k,
                #Tmp_struct.new(v.sum / v.size, v.max, v.min, v.size)
                Tmp_struct.new(tmp_v.sum / tmp_v.size, tmp_v.max, tmp_v.min, tmp_v.size)
            ]
        }.map {|x|
            [
                x[0],
                [
                    x[1],
                    Twitter.find_by(twtid: x[0])
                ]
            ]
        }.to_h.select {|k, v|
            v[1] != nil and v[1].filesize_huge?
        }#.to_h

        STDERR.puts %!map_pic_infos():#{hash.size} => #{hash2.size}!

        hash2
    end

    def self.list_pic_infos(hash2)
        hash2.each do |k,val|
            v = val[0]
            #twt = Twitter.find_by(twtid: k)
            twt = val[1]
            if twt
                if twt.status != Twitter::TWT_STATUS::STATUS_PATROL
                    next
                end

                if twt.drawing_method and twt.drawing_method != Twitter::DRAWING_METHOD::DM_AI
                    next
                end

                if (twt.rating||0) < RATING_THRESHOLD
                    next
                end

                pred_str = sprintf(%!%3d!, twt.update_frequency)
                postdate = twt.last_post_datetime.in_time_zone('Tokyo').strftime("%y/%m/%d")
                dayn = sprintf("%3d", Util::get_date_delta(twt.last_post_datetime))
                inf = %![#{pred_str}] #{postdate}(#{dayn})【#{twt.rating}/#{twt.r18}】#{twt.twtname}(@#{k})!
            else
                inf = %!"@#{k}"!
            end
            msg = sprintf(%!%5d %10s %s!,
                v.cnt,
                Util::formatFileSizeKB(v.avg),
                inf)
            STDERR.puts(msg)
        end
    end

    LOW_PRIORITY_IGNORE_KEY = "X00.低頻度&優先度低(最近アクセス)"

    def self.get_key_elem_sub(twt, dayn, pred, chk, todo_cnt, unaccessible_twt_count, lad_n)

        freq_n = 350
        month_v = [dayn / 30, 9].min
        pred_val = Util::format_num(pred, 15).to_s + "件"

        if (chk or Tweet.has_acquisition_schedule?(twt.twtid) or todo_cnt > 0) and dayn > 0
            if unaccessible_twt_count > 0
                if twt.update_frequency >= freq_n
                    key = "999.[取得不可物件あり]取得対象物件あり[#{pred_val}](高頻度)"
                else
                    key = "99#{month_v}.[取得不可物件あり]取得対象物件あり[#{pred_val}]"
                end
            else
                if twt.update_frequency >= freq_n
                    key = "098. 取得対象物件あり[#{pred_val}](高頻度)"
                else
                    key = "99#{month_v}. 取得対象物件あり[#{pred_val}]"
                end
            end
            return key
        end

        if unaccessible_twt_count > 0 and (twt.rating||0) >= 84
            return "998.取得不可物件あり"
        end

        if !(twt.twtname.presence) and (twt.rating||0) >= 84
            if twt.update_frequency >= freq_n
                return "095.名前未設定[#{pred_val}](高頻度)"
            else
                return "955.名前未設定[#{pred_val}]"
            end
        end

        if Util::get_date_delta(twt.created_at) <= 30
            if twt.update_frequency >= freq_n
                return "055.最近登録[#{pred_val}](高頻度)"
            else
                if dayn < 7 and pred < 10
                else
                    return "953.最近登録[#{pred_val}]"
                end
            end
        end

        if twt.filenum < 200 and twt.rating >= 85
            if twt.update_frequency >= freq_n
                return "054.ファイル数少[#{pred_val}](高頻度)"
            else
                if dayn < 7 and pred < 10
                else
                    return "951.ファイル数少[#{month_v}ヶ月|#{pred_val}]"
                end
            end
        end

        if twt.no_disp?(dayn)
            return LOW_PRIORITY_IGNORE_KEY
        end

        if dayn < 1
            STDERR.puts %!@#{twt.twtid}(#{twt.twtname})\t#{dayn}!
            return "600.当日取得した分"
        end

        if lad_n <= 3
            return "666.当日アクセス"
        end

        r_low = 80
        if twt.rating < r_low
            return "700.低優先度(#{twt.rating})"
        end

        r_u = 1
        r_s = Util::format_num(twt.rating, r_u)
=begin
        if twt.update_frequency >= freq_n
            if twt.rating >= 86 and dayn > 6
                p_s = Util::format_num(pred, 25)
                if pred < 25
                    return "011.前日/当日分[#{r_s}]"
                else
                    return "012.前日/当日分(#{p_s})"
                end
            elsif twt.rating >= 84
                week_n = Util::format_num(dayn / 7, 1)
                return "013.[#{week_n}w]前日/当日分:#{r_s}"
            end
        end
=end
        if twt.update_frequency >= freq_n and twt.rating >= 84
            if twt.update_frequency > 500 or dayn >= 7 or twt.rating >= 86
                week_n = Util::format_num(dayn / 7, 1)
                return "013.[#{week_n}週]前日/当日分:【#{r_s}】"
            end
        end
        
        month_n = Util::format_num(month_v, 1)
        p_s = Util::format_num(pred, 15)
        if month_v > 0
            r_s = Util::format_num(twt.rating, 4)
            cate_no = 890
            #%!#{cate_no}.#{month_n}ヵ月|#{r_s}|#{p_s}!
            %!#{cate_no}.#{month_n}ヵ月【#{r_s}～】!
        else
            r_s = Util::format_num(twt.rating, 1)
            week_n = Util::format_num(dayn / 7, 1)
            if twt.rating > 85
                cate_no = 850
                #%!#{cate_no}.#{p_s}件↑|#{week_n}週|【#{r_s}】!
                %!#{cate_no}.#{p_s}件↑【#{r_s}】!
            else
                cate_no = 810
                #%!#{cate_no}.【#{r_s}】|#{p_s}件↑!
                %!#{cate_no}.#{week_n}週【#{r_s}】!
            end
        end
    end

    def self.get_key_elem(twt, k, v, url_list, chk, unaccessible_tweet_records)
        postdate = twt.last_post_datetime.in_time_zone('Tokyo').strftime("%y/%m/%d %H:%M")
        dayn = Util::get_date_delta(twt.last_post_datetime)
        avg = v.avg / 1024
        #pred = twt.prediction
        pred = twt.prediction_h_ex
        lad_n = twt.last_access_datetime_days_elapsed

        unaccessible_twt_count = Tweet::unaccessible_twt_count(unaccessible_tweet_records, k)

        elem = []
        elem << k
        elem << %!"#{twt.twtname}"!
        elem << twt.update_frequency
        elem << postdate
        elem << dayn
        elem << twt.rating
        elem << twt.r18
        elem << avg
        elem << v.cnt
        elem << pred
        if url_list
            todo_cnt = url_list.todo_cnt
            url_cnt = url_list.url_cnt
        else
            todo_cnt = 0
            url_cnt = 0
        end
        elem << todo_cnt
        elem << url_cnt
        elem << unaccessible_twt_count


        key1 = get_key_elem_sub(twt, dayn, pred, chk, todo_cnt, unaccessible_twt_count, lad_n)
        #key2 = Util::format_num(twt.rating, 1)
        #key3 = Util::format_num(pred, 10)
        #key = "#{key1}|||#{key2}|||#{key3}"

        #key2 = Util::format_num(twt.last_access_datetime_days_elapsed / 7, 1)
        key2 = Util::format_num(dayn / 7, 1)
        key3 = Util::format_num(pred, 10)
        key = "#{key1}|||#{key2}週|||#{key3}件↑"

        [key, elem]
    end

    def self.build_pic_info_list(hash)

        STDERR.puts %!build_pic_info_list >>>!
        known_twt_url_list, _ = Twitter::url_list("all")
        STDERR.puts %!build_pic_info_list yyy!
        url_list_summary_h = Tweet::url_list_summary_hash(known_twt_url_list)
        STDERR.puts %!build_pic_info_list xxx!

        unaccessible_tweet_records = Tweet::unaccessible_tweet

        chk_screen_name_list = Util::checking_screen_names
        chk_hash = {}
        chk_screen_name_list.each  {|x| chk_hash[x] = true}

        list = Hash.new { |h, k| h[k] = [] }
        hash.each do |k,val|
            v = val[0]
            twt = val[1]
            unless twt
                next
            end

            if twt.status != Twitter::TWT_STATUS::STATUS_PATROL and twt.status != Twitter::TWT_STATUS::STATUS_VID_PATROL
                next
            end

            if twt.drawing_method and twt.drawing_method != Twitter::DRAWING_METHOD::DM_AI
                next
            end

            if (twt.rating||0) < RATING_THRESHOLD
                next
            end

            # if twt.ul_freq_low?
            #     next
            # end

            key, elem = get_key_elem(twt, k, v, url_list_summary_h[k], chk_hash[k], unaccessible_tweet_records)

            if key.start_with?(LOW_PRIORITY_IGNORE_KEY)
                next
            end
            list[key] << elem
        end

        STDERR.puts %!<<< build_pic_info_list !
        list
    end

    def self.output_csv(list)
        screen_names = []
        #list2 = list.sort_by {|k,v| k}.to_h
        list2 = list.sort_by {|k,v| k}.reverse.to_h
        list2.each do |k, v|
            v.each do |line|
                #puts line
                #STDERR.puts "########################"
                STDERR.puts(%!#{k}(#{v.size}),#{line.join(",")}!)
                #STDERR.puts "########################"

                screen_names << line[0]
            end
        end

        screen_names
    end

    def self.get_sp_ids()
        twts = Twitter.select {|x| x.sp?}
        #twts = twts.sort_by {|twt| [twt.last_post_datetime, (twt.rating||0)]}.reverse
        twts = twts.sort_by {|twt| [(twt.rating||0), twt.last_post_datetime]}.reverse
        STDERR.puts %!get_sp_ids:#{twts.size}!

        hash3 = twts.map {|x|
            [
                x.twtid,
                [
                    Tmp_struct.new(x.filesize, x.filesize, x.filesize, 0),
                    x
                ]
            ]
        }
        STDERR.puts %!get_sp_ids:#{hash3.size}!

        list = build_pic_info_list(hash3)

        keys = output_csv(list)

        puts "END"
        puts Time.now.strftime("%Y/%m/%d")

        keys
    end

=begin
    def self.sort_tmp(x)
        twt = x[1]
        if twt
            STDERR.puts "#{twt.rating}"
            #[twt.last_post_datetime, -(twt.rating||0)]
            #[twt.prediction2]
            #[-(twt.rating||0), -twt.prediction2]
            [twt.twtname,0]
        else
            [0,0]
        end
    end

    def self.load_pic_info_tsv()
        hash = get_pic_infos_ex

        STDERR.puts %!load_pic_info_tsv:#{hash.size}!

        threshold_kb = FILESIZE_THRESHOLD
        hash2 = map_pic_infos(hash, threshold_kb)

        if hash2
            STDERR.puts "#{hash2.to_a.last}"

            hash3 = hash2.sort_by {|k, x|
                sort_tmp(x)
            }.to_h

            STDERR.puts "#{hash3.to_a.last}"

            list = build_pic_info_list(hash3)

            keys = output_csv(list)
        else
            STDERR.puts %!???#{hash2}hash2!
        end
        keys
    end
=end

    def self.get_pic_filesize_list()
        hash = get_pic_infos_ex

        hash2 = hash.map {|k,v|
            [
                k,
                v.sum / v.size
            ]
        }.to_h

        hash2
    end

    def self.filesize_huge?(filesize)
        (filesize||0) > Twt::FILESIZE_THRESHOLD
    end

    def self.filesize_big?(filesize)
        (filesize||0) > Twt::FILESIZE_B_THRESHOLD
    end

    def self.filesize_v_huge?(filesize)
        #STDERR.puts %!filesize_v_huge?:#{filesize}\t#{Twt::FILESIZE_V_HUGE}!
        (filesize||0) > Twt::FILESIZE_V_HUGE
    end

    def self.reg_filesize()
        STDERR.puts "### reg_filesize >>>"
        pic_infos = init_pic_infos
        pic_infos.each do |k,v|
            twt = Twitter.find_by(twtid: k)
            unless twt
                msg = %!不明なID:"#{k}"!
                Rails.logger.warn(msg)
                next
            end

            twt_params = {}
            tmp_v = v.last(FILESIZE_SAMPLE_N)
            avg = tmp_v.sum / tmp_v.size

            if twt.filesize
                if Twt::filesize_huge?(twt.filesize)
                    if Twt::filesize_huge?(avg)
                        twt_params[:filesize] = avg
                    elsif (avg) < (twt.filesize * 90 / 100)
                        percent = avg * 100 / twt.filesize
                        msg = %![reg_filesize] サイズが小さくなっている:#{Util::formatFileSize twt.filesize} -> #{Util::formatFileSize avg}(#{percent}%)[@#{k}(#{twt.twtname})]!
                        Rails.logger.warn(msg)
                        twt_params[:filesize] = avg
                    else
                    end
                else
                    twt_params[:filesize] = avg
                end
            else
                twt_params[:filesize] = avg
            end

            if twt_params.size > 0
                if filesize_huge?(avg)
                    msg = %!更新内容 => #{twt_params} @#{k}(#{twt.twtname})!
                    Rails.logger.info(msg)
                end

                twt.update(twt_params)
            end
        end

        STDERR.puts "### reg_filesize <<<"
    end

    def self.list_vid
        twts = Twitter.select {|x| (x.video_cnt||0) > 0}.sort_by {|x| x.video_cnt}.reverse
        twts.each do |twt|
            if twt.private?#_account == Twitter::TWT_VISIBILITY::TV_PRIVATE
                next
            end

            puts %!#{twt.twtid},"#{twt.twtname}",#{twt.video_cnt},#{twt.private_account},#{twt.rating}!
        end

        puts "END"
        puts Time.now.strftime("%Y/%m/%d")

        twts.map {|x| x.twtid}
    end

    def self.mov_url_list
        txts = Util::load_mov_urls()

        mov_url_list = []
        txts.each do |line|
            case line
            when /^$/
                next
            when TWT_POST_PHOTO_URL_RGX
                # 無視する
                next
            when TWT_POST_URL_RGX
                screen_name = $1
                tweet_id = $2.to_i
                p_no = 0
                mov_url_list << [screen_name, tweet_id, p_no]
            else
                STDERR.puts %![warning]\t#{line}!
                next
            end
        end

        list = mov_url_list.uniq.sort_by {|x| x[1]}
        dup = Util::get_dup_elem(list)
        # dup.each do |x|
        #     STDERR.puts "重複:#{x}"
        # end
        STDERR.puts "重複:#{dup.size}"
        list
    end

    def self.mov_url_hash_to_list(mov_url_hash)
        mov_url_list = []
        mov_url_hash.sort_by {|k,v| [v.size, k.downcase]}.to_h.each do |k,v|
            head = ""
            twt = Twitter.find_by_twtid_ignore_case(k)
            if twt
                if twt.private?
                    STDERR.puts %!非公開アカウントなので除外:@#{k}!
                    next
                end
                head = %!#{twt.twtname}(@#{twt.twtid})【#{twt.rating}|#{twt.r18}】!
            else
                head = %!@#{k}!
                STDERR.puts %!動画未登録:#{head}!
            end
            mov_url_list << %!動画#{head}!

            v.sort_by {|x| x.tweet_id}.each do |x|
                tweet = Tweet.find_by(tweet_id: x.tweet_id)
                if tweet and tweet.status == Tweet::StatusEnum::SAVED
                    # TODO:これだと静止画保存済みで動画未保存も除外されてしまうので別ステータス追加する
                    STDERR.puts %!DB登録あり:#{x.tweet_id}\t"#{tweet.status}"\t@#{x.screen_name}!
                    next
                end

                url = Twt::twt_tweet_url(x.screen_name, x.tweet_id)
                mov_url_list << url
            end
        end
        mov_url_list
    end

    def self.mov_filename_ex(filename)
        if filename =~ /^(\d+)(.*)/
            tweet_id = $1.to_i
            rest = $2
        elsif filename =~ /^\w+\s+(\d+)(.*)/
            tweet_id = $1.to_i
            rest = $2
        elsif filename =~ /[^\s]+\s+(\d+)(.*)/
            tweet_id = $1.to_i
            rest = $2
        end
        [tweet_id, rest]
    end

    # =========================================================================
    # 
    # =========================================================================
    class TwtDirs
        def initialize
            path_list = Util::glob(TWT_CURRENT_DIR_PATH)
            @twt_user_list = path_list.map {|x| File.basename(x).downcase}
        end
    
        def user_exist?(twtid)
            #STDERR.puts %![dbg y]#{twtid}!
            return @twt_user_list.include? twtid.downcase
        end
    end

    # =========================================================================
    # 
    # =========================================================================
    class TwtPicFile
        attr_accessor :path, :timestamp

        def initialize(path:, timestamp:)
            @path = path
            @timestamp = timestamp
        end

        def <=>(other)
            return nil unless other.is_a?(TwtPicFile)
            [timestamp, path] <=> [other.timestamp, other.path]
        end

        def filename = File.basename @path

        def time2tweet_id
            Twt::time2tweet_id(@timestamp)
        end

        def tweet_id_with_comma
            Twt::tweet_id_with_comma self.time2tweet_id
        end
    end

    # =========================================================================
    # 
    # =========================================================================
    class SpDir
        attr_accessor :path, :dirname, :screen_name, :twt, :latest_date, :sp_chk, :file_cnt

        def initialize(dirpath, dirname, screen_name, twt, latest_date, sp_chk, file_cnt)
            @dirpath = dirpath
            @dirname = dirname
            @screen_name = screen_name
            @twt = twt
            @latest_date = latest_date
            @sp_chk = sp_chk
            @file_cnt = file_cnt
        end

        WORD_LIST = ["マイナス",
                    "プラス",
                    "更新なし",
                    "更新停止",
                    "少ない",
                    "多い",
                    "凍結",
                    "鍵垢",
                    "なし",
                    "ない",
                ]

        def search_word
            self.dirname.strip.gsub(/ /, "_")
        end

        def search_word2
            if self.dirname =~ /^(\w+)/
                $1
            else
                search_word
            end
        end

        def group_key(to_be_obtain_list)
            if self.twt
                if to_be_obtain_list.has_key?(self.screen_name)
                    todo_s = "!取得対象あり:"
                end

                dayn = 2
                if self.twt.last_access_datetime and self.twt.last_access_datetime_days_elapsed < dayn
                    today_s = "本日アクセス"
                else
                    today_s = ""
                end

                if self.twt.sp2?
                    target_s = ""
                else
                    target_s = "対象外"
                end

                if self.twt.twtname.presence
                else
                    name_s = "名前未設定"
                end
            else
                #today_s = ""
                return "!"
            end

            word = nil
            WORD_LIST.each do |w|
                if self.dirname.end_with?(w)
                    word = w
                    break
                end
            end

            if word
                hosoku = "補足!あり'#{word}'"
            else
                hosoku = "補足なし"
            end

            if (self.file_cnt||0) == 0
                file_s = "ファイルなし"
            elsif (self.file_cnt||0) <= 3
                if target_s == ""
                    file_s = "★注意★対象なのにファイル少ない"
                else
                    file_s = "ファイル少ない"
                end
            end

            if target_s == ""
                %!#{todo_s}#{today_s}:#{target_s}:#{hosoku}:#{file_s}:#{name_s}!
            else
                %!#{todo_s}#{today_s}:#{target_s}:#{name_s}!
            end
        end
    end
end


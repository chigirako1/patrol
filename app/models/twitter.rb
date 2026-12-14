class Twitter < ApplicationRecord
    include UrlTxtReader

    validates :twtid, uniqueness: true
    belongs_to :artists, :class_name => 'Artist', optional: true

    attr_accessor :url_list, :unaccessible_url_cnt

    TWT_H_SEPARATOR = "::"

    TWT_KEYWORD_SP = "\tSP"
    TWT_KEYWORD_SP_S = "#{TWT_KEYWORD_SP}#{TWT_H_SEPARATOR}-"# + gkey_work

    SORT_PRIORITY_RAT = 85

    module TWT_STATUS
        STATUS_PATROL = "TWT巡回"
        STATUS_VID_PATROL = "動画チェック"
        STATUS_NO_PATROL = "TWT巡回不要"
        STATUS_NO_UPDATE_LT = "長期更新なし"
        STATUS_NO_PATROL_PXV_CHECK = "TWT巡回不要(PXVチェック)"
        STATUS_NO_UPDATE_IM = "最近更新してない？"
        STATUS_DELETED = "削除"
        STATUS_NOT_EXIST = "存在しない"
        STATUS_FROZEN = "凍結"
        STATUS_PRIVATE = "非公開アカウント"
        STATUS_WAITING = "フォロー許可待ち"#承認？
        STATUS_ANOTHER = "別アカウントに移行"
        STATUS_SCREEN_NAME_CHANGED = "アカウントID変更"

        STATUS_CHECK = "状況チェック"
        STATUS_UNSET = "(未設定)"
    end

    module TWT_VISIBILITY
        TV_OPEN = "公開"
        TV_PRIVATE = "非公開"
    end

    module DRAWING_METHOD
        DM_HAND = "手描き"
        DM_AI = "AI"
        DM_3D = "3D"
        DM_REPRINT = "パクリ"
    end

    module SEARCH_TARGET
        AUTO = "(自動判断)"
        TWT_TWTID = "twitter_twtid"
        TWT_TWTNAME = "twtname"
        TWT_ID_AND_NAME = "(both)"
    end

    module MATCH_METHOD
        AUTO = "auto"
        PARTIAL_MATCH = "partial_match"
        PERFECT_MATCH = "perfect_match"
        BEGIN_MATCH = "begin_match"
        END_MATCH = "end_match"
    end

    module RESTRICT
        R18 = "R18"
        R15 = "R15"
        R12 = "R12"
        R0 = "R0"
        NOTHING = "全年齢"
    end

    module DISP_TAB #disp_tab_target
        DT_POST = "ポスト"
        DT_REPLY = "返信"
        DT_MEDIA = "メディア"
        DT_PIC = "静止画"
        DT_NO_SPEC = "()"
        DT_SP = "SP対象"
    end
        
    def self.find_by_twtid_ignore_case(twtid, ignore=true)
        if twtid == nil
            return nil
        end

        if ignore
            records = Twitter.where('UPPER(twtid) = ?', twtid.upcase)
            if records.size > 1
                msg = %!"@#{twtid}":#{records.size}件のレコードが見つかりました =>!
                STDERR.puts msg
                Rails.logger.warn(msg)
                records.each do |x|
                    STDERR.puts %!\t"#{x.twtname}"(@#{x.twtid})!
                end
            end
            records.first
        else
            Twitter.find_by(twtid: twtid)
        end
    end

    def self.search_records(search_word, drawing_method=nil)
        search_word_p = "%#{search_word}%"
        where_phrase = %!twtid LIKE "#{search_word_p}" OR twtname LIKE "#{search_word_p}"!

        twitters = Twitter.all
        twitters = twitters.where(where_phrase)
        twitters = twitters.select {|x| x.search_target?}
        twitters = twitters.sort_by {|x| [x.drawing_method||"", -(x.rating||0)]}
        
        if drawing_method
            twitters = twitters.select {|x| !(x.drawing_method.presence) || x.drawing_method == drawing_method}
        end

        twitters
    end

    def self.looks(target_col, search_word, match_method)
        search_word.strip!
        puts %!["#{target_col}", "#{search_word}", "#{match_method}"]!

        if target_col == SEARCH_TARGET::AUTO
            if search_word =~ /^\w+$/
                #target_col = SEARCH_TARGET::TWT_TWTID
                target_col = SEARCH_TARGET::TWT_ID_AND_NAME
            elsif search_word =~ /@(\w+)/
                target_col = SEARCH_TARGET::TWT_TWTID
                search_word = $1
            #elsif search_word =~ %r!twitter\.com/(\w+)! or
            #    search_word =~ %r!x\.com/(\w+)!
            elsif search_word =~ Twt::TWT_URL_SCREEN_NAME_RGX
                target_col = SEARCH_TARGET::TWT_TWTID
                search_word = $1
            else
                target_col = SEARCH_TARGET::TWT_TWTNAME
            end
        end

        if match_method == MATCH_METHOD::AUTO
            case target_col
            when SEARCH_TARGET::TWT_TWTID
                #match_method = "perfect_match"
                match_method = MATCH_METHOD::PARTIAL_MATCH
            else
                match_method = MATCH_METHOD::PARTIAL_MATCH
            end
        end

        puts %!#{target_col}, #{search_word}, #{match_method}!

        search_word_p = ""
        case match_method
        when MATCH_METHOD::PERFECT_MATCH
            search_word_p = search_word
        when MATCH_METHOD::BEGIN_MATCH
            search_word_p = "#{search_word}%"
        when MATCH_METHOD::END_MATCH
            search_word_p = "%#{search_word}"
        when MATCH_METHOD::PARTIAL_MATCH
            search_word_p = "%#{search_word}%"
        else
            search_word_p = search_word
        end

        if target_col != SEARCH_TARGET::TWT_ID_AND_NAME
            col = "#{target_col} LIKE?"
            puts %!対象="#{col}"\t検索ワード="#{search_word_p}"!
            [col, search_word_p]
        else
            col = nil
            where_phrase = %!#{SEARCH_TARGET::TWT_TWTID} LIKE "#{search_word_p}" OR #{SEARCH_TARGET::TWT_TWTNAME} LIKE "#{search_word_p}"!
            [col, where_phrase]
        end
    end

    def self.get_records_by_pxvid(pxv_user_id)
        Twitter.where(pxvid: pxv_user_id)
    end

    def self.all_twt_id_list()
        ids = Twitter.all.map {|x| x.twtid}
    end

    def self.get_unregisterd_pxv_user_id_list()
        unregisterd_pxv_user_id_list = []
        
        pxvids_in_twt_table = Twitter.select('pxvid').map {|x| x.pxvid}.compact.sort.uniq
        pxvids_in_twt_table.each do |pxvid|
            p = Artist.find_by(pxvid: pxvid)
            if p
            else
                puts %!PXV DB未登録:"#{pxvid}"!
                unregisterd_pxv_user_id_list << pxvid
            end
        end
        unregisterd_pxv_user_id_list
    end

    def self.unassociated_pxv_uids()
        unassociated_pxv_uids = []
        
        pxvids_in_twt_table = Twitter.select('pxvid').map {|x| x.pxvid}.compact.sort.uniq
        pxvids_in_twt_table.each do |pxvid|
            p = Artist.find_by(pxvid: pxvid)
            if p
                if p.twtid.presence
                else
                    unassociated_pxv_uids << pxvid
                end
            else
            end
        end
        unassociated_pxv_uids
    end

    def self.unassociated_twt_screen_names()
        unassociated_twt_screen_names = []
        
        twtids_in_pxv_table = Artist.select('twtid').map {|x| x.twtid}.compact.sort.uniq
        twtids_in_pxv_table.each do |twtid|
            t = Twitter.find_by(twtid: twtid)
            if t
                if t.pxvid.presence
                else
                    unassociated_twt_screen_names << twtid
                end
            else
            end
        end
        unassociated_twt_screen_names
    end

    def self.url_list(filename)
        STDERR.puts %!Twitter::url_list="#{filename}"!
        path = UrlTxtReader::get_path(filename)
        _, twt_url_infos, _ = UrlTxtReader::get_url_txt_info(path)
        
        pxv_chk = false
        known_twt_url_list, unknown_twt_url_list, _ = Twitter::twt_user_classify(twt_url_infos, pxv_chk)
        [known_twt_url_list, unknown_twt_url_list]
    end

    def self.grp_stat(twitters)
    end

    def self.twt_user_classify(twt_url_infos, pxv_chk=true)
        pxvid_list = []
        registered_twt_acnt_list = {}
        unregistered_twt_acnt_list = {}
        twt_url_infos.each do |twt_id, twt_url_info|
            if pxv_chk
                pxv = Artist.find_by_twtid_ignore_case(twt_id)
                ignore_case = true
            else
                pxv = nil
                ignore_case = false
            end
            twt = Twitter.find_by_twtid_ignore_case(twt_id, ignore_case)
            if twt and pxv
                if pxv.active?
                    pxvid_list << pxv.pxvid
                else
                    registered_twt_acnt_list[twt_id] = twt_url_info.url_list
                end
            elsif pxv
                pxvid_list << pxv.pxvid
            elsif twt
                registered_twt_acnt_list[twt_id] = twt_url_info.url_list
            else
                unregistered_twt_acnt_list[twt_id] = twt_url_info.url_list
            end
        end

        [registered_twt_acnt_list, unregistered_twt_acnt_list, pxvid_list]
    end
    
    def self.twt_build_group(twt_url_list)
        list = []
        twt_url_list.each do |screen_name, url_list|
            twt = Twitter.find_by_twtid_ignore_case(screen_name)

            if twt.pxvid.presence
                pxv = Artist.find_by(pxvid: twt.pxvid)
            else
                pxv = Artist.find_by(twtid: twt.twtid)
            end

            list << [screen_name, url_list, twt, pxv]
        end
        list.sort_by {|x|
            url_list = x[1];
            twt = x[2];
            pxv = x[3];
            pxv_exist = pxv == nil ? 0:1;
            pxv_e = [];
            #pxv_e = [pxv.status||"", pxv.last_access_datetime||""] if pxv;
            pxv_e = [pxv.status||"", -(pxv.rating||0)] if pxv;
            pxv_status = pxv.status if pxv;
            pxv_feature = pxv.feature if pxv;

            [
                pxv_exist,
                pxv_feature,
                pxv_status||"",
                pxv_e,
                twt.drawing_method||"",
                twt.status||"",
                -url_list.size,
                -(twt.rating || 0),
                twt.r18||"",
                twt.last_access_datetime||"",
                twt.last_post_datetime||"",
            ]
        }
    end

    def rating_ex
        point = (self.rating||0)
        case self.r18
        when RESTRICT::R18
            point += 2
        when RESTRICT::R15
            point += 1
        else
        end
        point
    end

    def r18to_i
        case self.r18
        when RESTRICT::R18
            18
        when RESTRICT::R15
            15
        when RESTRICT::R12
            12
        else
            0
        end
    end

    def last_dl_datetime_disp
        get_date_info(last_dl_datetime)
    end

    def last_access_datetime_disp
        get_date_info(last_access_datetime)
    end

    def unset?
        #if !self.status.presence and (self.rating||0) == 0
        if (self.rating||0) == 0
            return true
        end

        if self.status == Twitter::TWT_STATUS::STATUS_WAITING
            return true
        end

        if self.update_chk? and self.select_cond_post_date
            return true
        end

        false
    end

    def filesize_huge?
        if Twt::filesize_huge?(self.filesize)
            true
        else
            false
        end
    end

    def filesize_kb
        sprintf("(%d KB)", filesize / 1024)
    end

    def ul_freq_low?
        unless  self.update_frequency
            return nil
        end

        if self.update_frequency < Twt::UL_FREQUECNTY_THRESHOLD
            true
        else
            false
        end
    end

    def private?
        self.private_account == Twitter::TWT_VISIBILITY::TV_PRIVATE
    end

    def sp2?
        self.sp? and ((self.rating||0) >= Twt::RATING_THRESHOLD)
    end

    def sp?
        #STDERR.puts %!sp?:#{0}!
        
        if self.private?
            return false
        end

        if self.status != Twitter::TWT_STATUS::STATUS_PATROL
            return false
        end

        #unless (twitter.rating and twitter.rating >= Twt::RATING_THRESHOLD)
        #    return false
        #end

        #if self.disp_tab_target == Twitter::DISP_TAB::DT_POST and (self.filesize||0) > Twt::FILESIZE_A_THRESHOLD
        # if self.disp_tab_target == Twitter::DISP_TAB::DT_MEDIA and (self.update_frequency||0) > 200 and (self.rating||0) >= 84
        #     return true
        # end

        if self.disp_tab_target == Twitter::DISP_TAB::DT_SP
            return true
         end
        
        if Twt::filesize_v_huge?(self.filesize) and (self.update_frequency||0) > Twt::UPLOAD_FREQ_THRE_V
            #STDERR.puts %!sp?: #{self.filesize} bytes, #{self.update_frequency}/100 "#{self.twtname}[@#{self.twtid}]"!
            true
        elsif filesize_huge?
            if ul_freq_low?
                false
            else
                true
            end
        elsif Twt::filesize_big?(self.filesize) and (self.update_frequency||0) > Twt::UPLOAD_FREQ_THRE_N
            true
        else
            false
        end
    end

    def low_priority_and_recently_accessed?(r = 85, lad = 3)
        if (self.rating||0) < r and self.last_access_day_num < lad
            true
        else
            false
        end
    end

    def no_disp?(dayn)
        if self.low_priority_and_recently_accessed?(84, 3)
            return true
        end

        if self.low_priority_and_recently_accessed?(85, 1)
            return true
        end

        if self.rating < 85
            if dayn > 30
            elsif self.prediction < 15
                return true
            end
        end

        if self.rating < 85 and dayn < 10 or
            self.rating < 84 and dayn < 20
            self.rating < 83 and dayn < 30
            return true
        end

        ra = 80
        if self.rating < ra
            d = ra - self.rating - 1
            ndays = 30 + (d * 30)
            if dayn < ndays
                return true
            end
        end
        
        false
    end

    def calc_n_days
        if self.fetch_pred_n and self.update_frequency and self.update_frequency != 0
            self.fetch_pred_n * 100 / self.update_frequency
        else
            nil
        end
    end

    def has_unaccessible_tweet?
        if self.unaccessible_tweet_count > 0
            true
        else
            false
        end
    end

    def unaccessible_tweet_count
        h = Tweet::summary_hash(self.twtid)
        #p h
        if h and h[Tweet::StatusEnum::UNACCESSIBLE]
            h[Tweet::StatusEnum::UNACCESSIBLE]
        else
            0
        end
    end

    def get_summary_str
        Tweet::get_summary_str(self.twtid)
    end

    def twt_user_url
        Twt::twt_user_url(self.twtid)
    end

    def get_pic_filelist(force_read_all=true)
        if filenum == nil or filenum < Twt::FILENUM_T or force_read_all
            read_archive = true
        else
            read_archive = false
        end
        Twt::get_pic_filelist(twtid, read_archive)
    end

    def get_pic_filelist_ex()
        #list = get_pic_filelist
        list = get_pic_filelist(false)
        list = list.map {|x| [Twt::twt_path_str(x), x]}.sort.reverse
        list = list.map {|x| x[1]}
        list
    end

    def prediction(datetime_arg=nil)
        if self.update_frequency.presence
            if datetime_arg == nil
                dt = self.last_access_datetime
            else
                dt = datetime_arg
            end
            delta_d = get_date_delta(dt)
            pred = self.update_frequency * delta_d / 100
            pred
        else
            pred = 33
        end
    end

    # def prediction2()
    #     delta_d = get_date_delta(dt) + 1
    #     pred = update_frequency * delta_d / 100
    #     pred
    # end

    def prediction_h(dt)
        hours = Util::hours_from_now(dt)
        pred = ((self.update_frequency||0) / 24) * hours / 100
        pred
    end

    def prediction_h_ex()
        prediction_h(self.last_post_datetime||self.last_access_datetime)
    end

    def get_max_interval
        if self.max_interval
            max_interval = self.max_interval
        elsif (self.rating||0) > SORT_PRIORITY_RAT
            tbl = cnfg_tbl
            daysn = tbl[1][0]
            max_interval = daysn
        else
            max_interval = Float::INFINITY
        end
        max_interval
    end

    def get_fetch_pred_n
        if self.fetch_pred_n
            if true
                fetch_pred_n = self.fetch_pred_n * 100 / (self.update_frequency||1)
                #fetch_pred_n = self.fetch_pred_n
            else
                fetch_pred_n = Float::INFINITY
            end
        else
            fetch_pred_n = Float::INFINITY
        end
        fetch_pred_n
    end

    def sort_priority
        max_interval = get_max_interval
        fetch_pred_n = get_fetch_pred_n

        fac_x = [max_interval, fetch_pred_n].min

        pred = self.prediction_h_ex
        lad = self.last_access_day_num

        [
            -(self.rating||0),
            #max_interval,
            #fetch_pred_n,
            fac_x,
            #-(self.rating||0 / 5),
            -(lad / 90),
            -(self.rating||0),
            -(pred / 100),
            -(lad / 30),
            -(pred / 50),
            (self.filenum / 100),
            -(pred / 10),
            self.r18||"",
        ]
    end

    def point
        pt = self.rating||0
        
        case self.r18
        when RESTRICT::R18
            pt += 10
        when RESTRICT::R15
            pt += 5
        when RESTRICT::R12
        else
        end

        pt += self.prediction / 100

        lan = self.last_access_day_num
        if lan > 30
            pt += 20
        elsif lan > 20
            pt += 10
        elsif lan <= 1
            pt -= 10
        elsif lan <= 3
            pt -= (lan * 3)
        else
        end

        cdn = self.created_at_day_num
        if cdn < 7
            pt += 16
        elsif cdn < 14
            pt += 12
        elsif cdn < 21
            pt += 8
        elsif cdn < 28
            pt += 4
        elsif cdn > 365
            pt -= (cdn / (365 / 2))
        elsif cdn > 180
            pt -= 1
        else
        end

        pd = self.prediction
        if pd > 30
            pt += 15
        elsif pd > 20
            pt += 10
        elsif pd > 10
            pt += 5
        else
        end

        pt
    end

    def sort_val
        if artist_pxvid.presence
            1
        else
            0
        end
    end

    def sort_cond(cnt)
        #[x.drawing_method||"", x.prediction, x.rating||0, x.last_access_datetime]}.reverse
        [
            drawing_method||"", 
            status||"", 
            rating||0, 
            #last_access_datetime,
            #-prediction,
            prediction,
            last_access_datetime,
            -(cnt),
            r18
        ]
    end

    def todo_cnt_chk?(url_list_summary, todo_cnt)
        if url_list_summary
            ele = url_list_summary.find {|x| x.screen_name == self.twtid}
            if ele
                if ele.todo_cnt >= todo_cnt
                    return true
                end
            end
        end
        false
    end

    TwtStsStruct = Struct.new(:requiresChecking)

    def update_chk?
        pat = {
            TWT_STATUS::STATUS_PATROL => false,#すでにしている
            TWT_STATUS::STATUS_NO_PATROL => false,#しない
            TWT_STATUS::STATUS_NO_PATROL_PXV_CHECK => false,#pxvでよい
            TWT_STATUS::STATUS_DELETED => true,#1か月は復活できるらしいのでチェック
            TWT_STATUS::STATUS_NOT_EXIST => false,#存在しないのでチェック不能

            TWT_STATUS::STATUS_ANOTHER => true,#別アカウントで運用なので不要？

            TWT_STATUS::STATUS_NO_UPDATE_LT => true,
            TWT_STATUS::STATUS_NO_UPDATE_IM => true,
            TWT_STATUS::STATUS_FROZEN => true,#凍結は解除される場合がある？
            TWT_STATUS::STATUS_PRIVATE => true,#フォロー申請通った？
            TWT_STATUS::STATUS_WAITING => true,#フォロー申請通った？
            TWT_STATUS::STATUS_SCREEN_NAME_CHANGED => false,
        }

        if pat[self.status]
            true
        else
            false
        end
    end

    COND_DATA_HD = [
        #r, [pred, max, min-intvl]
        [95, [10,  40, 10]],
        [90, [10,  60, 20]],
        [85, [20,  90, 30]],
        [80, [30, 120, 40]],
        [70, [30, 150, 50]],
        [ 0, [60, 180,100]],
    ]
    COND_DATA_AI = [
        #r, [pred, max, min]
        [99, [30, 10, 1]],
        [98, [35, 15, 2]],
        [95, [40, 20, 3]],
        [91, [40, 25, 3]],
        #------------
        [90, [40, 25, 5]],
        #------------
        [89, [55, 30, 7]],
        [88, [60, 30, 7]],
        [87, [60, 30, 7]],
        [85, [65, 35, 10]],
        #------------
        [84, [70, 40, 14]],
        [83, [75, 45, 15]],
        [82, [80, 50, 20]],
        [80, [90, 60, 20]],
        #------------
        [75, [100, 75, 25]],
        [70, [150, 90, 30]],
        #------------
        [60, [150, 120, 40]],
        [50, [150, 150, 50]],
        [10, [100, 360, 90]],
        [0,  [200, 360, 100]],
    ]

    def select_cond_aio(pred_cond_gt)
        if self.rating == nil
            return true
        end

        if self.drawing_method == DRAWING_METHOD::DM_AI
            cond_data = COND_DATA_AI
        else
            cond_data = COND_DATA_HD
        end

        cond_data.each do |x|
            rat = x[0]
            if self.rating >= rat
                pred = x[1][0]
                max_intvl = x[1][1]
                min_intvl = x[1][2]
                elapsed = self.last_access_datetime_days_elapsed

                # インターバル
                if min_intvl > elapsed
                    #STDERR.puts %!#{rating}:"#{twtname}(@#{twtid})":#{min_intvl} > #{elapsed}!
                    return false
                end

                if elapsed > max_intvl
                    #STDERR.puts %!#{rating}:"#{twtname}(@#{twtid})":#{prediction}/#{elapsed}|#{pred}/#{max_intvl}!
                    return true
                end

                if pred_cond_gt > 0 and prediction < pred_cond_gt
                    #STDERR.puts %!#{rating}:"#{twtname}(@#{twtid})":#{prediction}/#{elapsed}|#{pred}/#{max_intvl}!
                    return false
                end

                if prediction > pred
                    #STDERR.puts %!#{rating}:"#{twtname}(@#{twtid})":#{prediction}/#{elapsed}|#{pred}/#{max_intvl}!
                    return true
                end

            end
        end
        false
    end

    def search_target?
        if self.status == TWT_STATUS::STATUS_PATROL or !self.status.presence
            return true
        end

        if update_chk? and select_cond_post_date
            return true
        end

        false
    end

    def select_cond_post_date
        if self.status == TWT_STATUS::STATUS_WAITING
            return true
        end

        if self.last_post_datetime
            num_of_days_elapased = get_date_delta(self.last_post_datetime)
            cond_day = num_of_days_elapased / 3
        else
            cond_day = 30
        end

        if last_access_datetime_p(cond_day)
            #指定日以内にアクセスしているので対象外

            #STDERR.puts %!@#{twtid}[#{status}]:#{num_of_days_elapased}(#{cond_day}):最近更新してない・対象外!
            #STDERR.puts %![select_cond_post_date]@#{twtid}:\t\t#{num_of_days_elapased}(#{cond_day}):最近更新してない・対象外!
            false
        else
            true
        end
    end

    def select_cond_no_pxv(days = 150)
        if artists_last_ul_datetime.presence
        else
            return true
        end

        artists_last_access_dayn = Util::get_date_delta(artists_last_access_datetime)

        if (Util::get_date_delta(artists_last_ul_datetime) > days and
            artists_last_access_dayn > days)
            return true
        end

        false
    end

    def sort_cond_val(value, dir, opt)
        val = value

        unless dir == "a"
            val = -(val||0)
        end

        if val and opt and opt =~ /^\d+$/
            val /= opt.to_i
        end

        val
    end

    def sort_cond_spec(cond)
        cond_array = []

        conds = cond.split(",")
        conds.each do |c|
            val = nil
            cs = c.strip.split(":")
            case cs[0]
            when "f"
=begin
        mapping = {
            "f" => "@filenum",
            "r" => "@rating"
        }
                var_name = mapping[cs[0]]
                val = instance_variable_get(var_name)
                if val
                    val = sort_cond_val(val, cs[1], cs[2])
                else
                    STDERR.puts %!#{val}!
                end
=end
                val = self.filenum
                val = sort_cond_val(val, cs[1], cs[2])
                #STDERR.puts %!#{self.filenum} => #{val}\t#{cs}!
            when "r"
                val = self.rating
                val = sort_cond_val(val, cs[1], cs[2])
            when "p"
                val = self.prediction
                val = sort_cond_val(val, cs[1], cs[2])
            else
                STDERR.puts %!unknown option:"#{cs[0]}"!
            end
            cond_array << val if val
        end

        cond_array
    end

    def key_for_group_by
        case status
        when Twitter::TWT_STATUS::STATUS_PATROL
            case drawing_method 
            when DRAWING_METHOD::DM_REPRINT
                %!b:#{drawing_method}!
            else
                %!x:#{drawing_method}-#{rating}-#{r18}!
            end
        when nil
            "a:nil"
        when ""
            %!a:"()"!
        else
            %!a:"#{status}"!
        end
    end

    def group_key_rap
        r_unit = 5
        rate_n = Util::format_num(self.rating, r_unit)
        lad_n = sprintf("%3d", self.last_access_datetime_days_elapsed / 7)
        pred_n = Util::format_num(self.prediction, 10)
        %!#{rate_n}#{Twitter::TWT_H_SEPARATOR}#{lad_n}週|#{pred_n}!
    end

    def group_sub(unit, number, gkey_work, x, digit:3, append_pre:"", append:"")
        w = Util::format_num(number, unit, digit)
        gkey_work.gsub(x, append_pre + w + append)
    end

    def group_sub_r(unit, number, gkey_work, x, digit:3)

        max_n = 10 ** digit
        num_w = max_n - number

        w = Util::format_num(num_w, unit, digit)

        w2 = number / unit * unit

        gkey_work.gsub(x, w + %!(#{w2})!)
    end

    #
    # ""
    #
    def group_spec(grp_sort_spec_arg)
        if self.status != Twitter::TWT_STATUS::STATUS_PATROL and self.rating.presence
            number = self.last_access_datetime_days_elapsed / 30
            return "\t#{self.status}#{TWT_H_SEPARATOR}#{number}ヶ月"
        end

        unset_disp = true
        gkey_work = grp_sort_spec_arg.gsub(/#.*/, "") #コメント部分を削る

        #STDERR.puts %!group_spec():\t#{gkey_work}!
        
        lade_s = nil
        low_rating_t = nil

        #regexp_pattern = /\{[a-zA-Z_]+\d*\}/
        regexp_pattern = /{.+?}/
        matches = grp_sort_spec_arg.scan(regexp_pattern)

        matches.each do |x|
            if x =~ /{(.*?)([a-zA-Z_]+)(\d*)(.*)}/
                prefix_s = $1
                start_str = $2
                unit = $3.to_i if $3 != ""
                postfix_s = $4
            end

            case start_str
            when "ad"
                unit = 1 unless unit
                number = self.last_access_datetime_days_elapsed
                gkey_work = group_sub(unit, number, gkey_work, x)
            when "am", "m"
                unit = 1 unless unit
                number = self.last_access_datetime_days_elapsed / 30
                gkey_work = group_sub(unit, number, gkey_work, x)
            when "aw", "w"
                unit = 1 unless unit
                number = self.last_access_datetime_days_elapsed / 7
                gkey_work = group_sub(unit, number, gkey_work, x)
            when "az"
                if unit
                    lade_s = unit
                    #STDERR.puts %!###-- #{lade_s} ###---!
                else
                    unit = 3
                end
                if false#self.last_access_datetime_days_elapsed < unit
                    gkey_work = group_sub(unit, number, gkey_work, x)
                elsif self.last_access_datetime_days_elapsed < 7 * 5
                    unit = 1
                    number = self.last_access_datetime_days_elapsed / 7
                    gkey_work = group_sub(unit, number, gkey_work, x, append_pre: "", append:"週")
                else
                    unit = 1
                    number = self.last_access_datetime_days_elapsed / 30
                    gkey_work = group_sub(unit, number, gkey_work, x, append_pre: "z", append:"ヶ月")
                end
            when "_ad"
                unit = 1 unless unit
                n = self.last_access_datetime_days_elapsed
                if n <= unit
                    w = "(#{n})"
                else
                    w = ""
                end
                gkey_work = gkey_work.gsub(x, w)
            when "cd"
                unit = 1 unless unit
                number = self.created_at_day_num
                gkey_work = group_sub(unit, number, gkey_work, x)
            when "cw"
                unit = 1 unless unit
                number = self.created_at_day_num / 7
                gkey_work = group_sub(unit, number, gkey_work, x)
            when "cm", "c"
                unit = 1 unless unit
                number = self.created_at_day_num / 30
                gkey_work = group_sub(unit, number, gkey_work, x)
            when "cyymm"
                if unit
                    lade_s = unit
                    #STDERR.puts %!### #{lade_s} ###!
                end
                yymm = self.created_at.strftime("%y/%m")
                gkey_work.gsub!(x, yymm)
                #STDERR.puts %!"#{x}"\t"#{yymm}"\t"#{gkey_work}"!
            when "dm"
                w = self.drawing_method||""
                gkey_work.gsub!(x, w)
            when "f"
                unit = 500 unless unit
                number = self.filenum
                gkey_work = group_sub(unit, number, gkey_work, x, digit:4)
            when "f_"
                unit = 500 unless unit
                number = self.filenum
                gkey_work = group_sub_r(unit, number, gkey_work, x, digit:4)
            when "p"
                unit = 10 unless unit
                number = self.prediction_h_ex
                gkey_work = group_sub(unit, number, gkey_work, x, digit:4)
            when "px"
                unit = 10 unless unit
                number = self.prediction_h_ex
                #gkey_work = group_sub(unit, number, gkey_work, x, digit:4)
                w = Util::format_num2(number, unit, 4)
                gkey_work = gkey_work.gsub(x, w)
            when "_p"
                unit = 10 unless unit
                #number = self.prediction
                number = self.prediction_h_ex
                if number >= unit
                    w = "#{unit}-"
                else
                    w = "-"
                end
                gkey_work = gkey_work.gsub(x, w)
            when "pw"
                unit = 1 unless unit
                number = Util::get_date_delta(self.last_post_datetime) / 7
                gkey_work = group_sub(unit, number, gkey_work, x)
            when "q"
                unit = 500 unless unit
                number = self.update_frequency
                gkey_work = group_sub(unit, number, gkey_work, x, digit:4)
            when "qq"
                unit = 1000 unless unit
                if self.update_frequency >= unit and self.filenum > 600
                    number = self.update_frequency
                    w = Util::format_num(number, unit, 4)

                    unit2 = 500
                    num2 = self.filenum / unit2 * unit2
                    digit = 4
                    max_n = 10 ** digit - self.filenum
                    f = Util::format_num(max_n, unit2, digit)

                    #gkey_work = "あとまわし(#{f})[約#{num2}ファイル～]" + TWT_H_SEPARATOR + "更新頻度#{w}～"
                    gkey_work = "あとまわし" + TWT_H_SEPARATOR + "(#{f})約#{num2}ファイル～"
                    break
                else
                    gkey_work.gsub!(x, "")
                end
            when "tweet_dt"
                if self.url_list
                    unit = 1 unless unit
                    tweet_id = url_list.oldest_tweet_id
                    if tweet_id
                        ts = Twt::get_timestamp(tweet_id)
                        number = Util::get_date_delta(ts) / 7
                    else
                        number = 0
                    end
                    gkey_work = group_sub(unit, number, gkey_work, x, append_pre:prefix_s, append:postfix_s)
                else
                    gkey_work.gsub!(x, "")
                end
            when "url_cnt"
                if self.url_list
                    unit = 1 unless unit
                    number = self.url_list.todo_cnt
                    if unit == 0
                        unit = 1
                        if number > 0
                            number = 1
                        else
                        end
                    end
                    gkey_work = group_sub(unit, number, gkey_work, x, append_pre:prefix_s, append:postfix_s)
                else
                    #STDERR.puts "url_cnt"
                    gkey_work.gsub!(x, "")
                end
            when "r"
                unit = 1 unless unit
                number = self.rating
                gkey_work = group_sub(unit, number, gkey_work, x)
            when "rr"
                unit = 1 unless unit
                number = self.rating
                w = Util::format_num(number, unit, 3)
                #gkey_work = group_sub(unit, number, gkey_work, x)
                word = %!#{w}(#{self.r18||""})!
                gkey_work.gsub!(x, word)
            when "restrict"
                gkey_work.gsub!(x, self.r18||"")
            when "interval"
                if unit
                    lade_s = unit
                end

                #if self.unaccessible_url_cnt and self.unaccessible_url_cnt > 0
                if false
                    if self.url_list and self.url_list.todo_cnt > 0
                        r_s = Util::format_num(self.rating, 1)
                        gkey_work = "アクセス不可あり:残件#{self.url_list.todo_cnt}件" + TWT_H_SEPARATOR + "#{r_s}"
                    else
                        r_s = Util::format_num(self.rating, 1)
                        gkey_work = "アクセス不可あり" + TWT_H_SEPARATOR + "#{r_s}"
                    end
                    break
                elsif self.interval_exceeded? true
                    if (self.rating||0) >= 84 and
                        (self.created_at_day_num <= 21 or (self.filenum||0) < 50) and
                        self.last_access_datetime_days_elapsed < 30 and
                        !(self.last_access_datetime_days_elapsed < 14 and self.prediction_h_ex < 15)

                        if true
                            prd = self.prediction_h_ex
                            prd_s = Util::format_num(prd, 15, 3)

                            r_s = Util::format_num(self.rating, 1)

                            weekn = self.last_access_datetime_days_elapsed / 7
                            w_s = Util::format_num(weekn, 1, 3)

                            if self.url_list
                                number = self.url_list.todo_cnt
                                u = Util::format_num(number, 1, 3)
                                u_s = %![残#{u}件]!
                            end

                            #gkey_work = "最近登録/少数:#{w_s}週|#{prd_s}件~" + TWT_H_SEPARATOR + "#{r_s}"
                            #gkey_work = "最近登録/少数#{w_s}週|【#{r_s}】#{u_s}" + TWT_H_SEPARATOR + "#{prd_s}件~"
                            gkey_work = "最近登録/少数#{w_s}週#{u_s}" + TWT_H_SEPARATOR + "#{prd_s}件~"
                        elsif true
                            r_s = Util::format_num(self.rating, 1)
                            gkey_work = "最近登録/少数" + TWT_H_SEPARATOR + "#{r_s}"
                        else
                            prd = self.prediction_h_ex
                            prd_s = Util::format_num(prd, 50, 3)

                            weekn = self.last_access_datetime_days_elapsed / 7
                            w_s = Util::format_num(weekn, 1, 3)
                            gkey_work = "最近登録/少数:#{prd_s}件~" + TWT_H_SEPARATOR + "#{w_s}w"
                        end
                        break
                    else
                        gkey_work.gsub!(x, "")
                    end
                elsif self.url_list and self.url_list.todo_cnt > 0
                    gkey_work.gsub!(x, "")
                else
                    #STDERR.puts "!!! @#{self.twtid} !!!"
                    number = self.last_access_datetime_days_elapsed / 30
                    r_s = Util::format_num(self.rating, 1)
                    m_s = "#{number}ヶ月"
                    if number == 0
                        w = self.last_access_datetime_days_elapsed / 7
                        m_s += "(#{w}週)"
                    end

                    if self.sp2?
                        gkey_work = %!\t後回し(SP):#{m_s}#{TWT_H_SEPARATOR}#{r_s}!
                    else
                        gkey_work = %!\t後回し:#{m_s}#{TWT_H_SEPARATOR}#{r_s}!
                    end
                    return gkey_work
                end
            when "method"
                gkey_work.gsub!(x, self.drawing_method||"")
            when "lowrate"
                unit = 80 unless unit
                low_rating_t = unit
                gkey_work.gsub!(x, "")
            when "unset"
                unset_disp = false
                gkey_work.gsub!(x, "")
            when "status"
                gkey_work.gsub!(x, self.status||"")
            else
                msg = %!wrong opt:"#{start_str}"!
                #Rails.logger.error(msg)
                STDERR.puts msg
            end
        end

        if self.rating.presence
            #STDERR.puts %!###xxx #{lade_s} xxx###!
            lade = self.last_access_datetime_days_elapsed
            lade_s = 4 unless lade_s

            #low_rating_t = 80

            if self.status != Twitter::TWT_STATUS::STATUS_PATROL
                "\t#{self.status}#{TWT_H_SEPARATOR}-"
            elsif self.sp2?
                if self.url_list
                    number = self.url_list.todo_cnt
                    u = Util::format_num(number, 1, 3)
                    u_s = %![残#{u}件]!
                else
                    u_s = ""
                end

                TWT_KEYWORD_SP_S + u_s
            elsif self.url_list and self.url_list.todo_cnt > 0
                gkey_work
            elsif lade < lade_s

                if false
                    w = self.prediction
                    str = Util::format_num(w, 10, 3)

                    #"\t0#{lade}.#{lade}日前アクセス#{TWT_H_SEPARATOR}#{str}↑"
                    "\t00.【#{self.rating}】#{lade}日前アクセス#{TWT_H_SEPARATOR}#{str}↑"
                else
                    "\t00.#{lade}日前アクセス#{TWT_H_SEPARATOR}【#{self.rating}】"
                end
            elsif low_rating_t and self.rating < low_rating_t
                number = self.last_access_datetime_days_elapsed / 7
                w = Util::format_num(number, 1, 3)
                #"\t低ランク(#{self.rating})#{TWT_H_SEPARATOR}#{w}週"
                "\t低ランク:#{w}週#{TWT_H_SEPARATOR}【#{self.rating}】"
            else
                gkey_work
            end
        else
            if unset_disp
                #"未設定#{TWT_H_SEPARATOR}" + gkey_work
                #w = self.last_access_datetime_days_elapsed / 7
                w = Util::get_date_delta(self.last_post_datetime) / 7
                str = Util::format_num(w, 1, 3)
                "未設定#{TWT_H_SEPARATOR}#{str}週-" 
            else
                if self.filesize_huge?
                    "ファイルサイズ大#{TWT_H_SEPARATOR}-" 
                else
                    gkey_work
                end
            end
        end
    end

    def created_d_s(months)
        if months >= 12
            work = 12
            n = 1
        elsif months >= 6
            work = 6
            n = 2
        elsif months >= 3
            work = 3
            n = 3
        else
            work = months
            n = 9 - work
        end
        "登録[#{n}]" + Util::format_num(work, 1)
    end

    def newcomer?
        if self.created_at_day_num <= 30
            true
        else
            false
        end
    end

    def a1o_auto_group_key(r_unit=5, newc=true, fs_chk=true)
        if fs_chk and sp?
            return "00.ファイルサイズ大#{Twitter::TWT_H_SEPARATOR}更新頻度#{Util::format_num(self.update_frequency, 100, 4)}～"
        end

        daysn =  self.last_access_datetime_days_elapsed
        lad_n = sprintf("%3d週", daysn / 7)
        lad_n2 = ""

        ndays_s = 7
        rat_1 = 90
        rat_a = 87
        rat_b = 84
        if daysn <= ndays_s
            if daysn < 1
                recent = "[20.本日アクセス]"
                p_unit = 1
            elsif self.rating >= rat_1
                recent = "[91.高評価(#{rat_1}↑)]最近アクセス"
                p_unit = 5
            elsif daysn < 2
                recent = "[21.昨日アクセス]"
                p_unit = 2
            elsif daysn < 3
                recent = "[22.一昨日アクセス]"
                p_unit = 3
            elsif self.rating >= rat_a
                #recent = "[56.高評価(#{rat_a}↑)]最近アクセス"
                recent = "[56.高評価(#{self.rating})]最近アクセス"
                p_unit = 5
            elsif rating < rat_b
                recent = "[24.1週間以内アクセス](#{rat_b}↓)"
                p_unit = 5
            else
                recent = "[25.1週間以内アクセス](#{rat_b}↑)"
                p_unit = 5
            end

            if false
                #created_n = Util::format_num(self.created_at_day_num / 30, 1)
                created_s = created_d_s(self.created_at_day_num / 30)
                key = %!#{created_s}ヶ月～|予測#{pred_n}～!
            elsif false
                pred_n = Util::format_num(self.prediction, p_unit)
                #key = "#{daysn}日|予測#{pred_n}～"
                rate_n = Util::format_num(self.rating, 10)
                key = %!評価#{rate_n}～|予測#{pred_n}～!
            else
                pred_n = Util::format_num(self.prediction, 3)
                key = %!予測#{pred_n}～!
            end
            rate_n = ""
        else
            p_unit = 20
            if daysn >= 365
                recent = "[59.数年経過]"
            elsif daysn >= 180
                recent = "[58.半年以上経過]"
            elsif daysn >= 90
                recent = "[57.数カ月経過]"
            elsif rating >= 90
                recent = "[95.高評価]最近アクセス"
                p_unit = 5
            elsif rating >= rat_a
                recent = "[56.高評価(#{rat_a}↑)]"
                p_unit = 10

                lad_n2 = %!|#{Util::format_num(daysn / 7, 4)}週～!
            elsif daysn >= 30
                recent = "[55.#{daysn / 30}カ月経過]"
            elsif self.prediction > 40
                recent = "[54.予測多い]"
            elsif daysn < 7 and self.prediction < 10
                recent = "[51.1週間以内アクセス&予測少]"
            else
                recent = "[52.#{ndays_s}日以上経過]"
            end
            pred_nn = Util::format_num(self.prediction, 40)
            pred_n = Util::format_num(self.prediction, p_unit)
            rate_n = %!評価#{Util::format_num(self.rating, r_unit)}～!
            key = %!<#{pred_nn}～>#{lad_n}|予測#{pred_n}～!
        end

        if newc
            if created_at_day_num <= 60
                newcomer = "90.新参|"
            elsif created_at_day_num > 365
                newcomer = "01.古株|"
            else
                newcomer = "50.中堅|"
            end
        else
            newcomer = ""
        end

        recent + newcomer + "|" + rate_n + lad_n2 + Twitter::TWT_H_SEPARATOR + key
    end

    def group_key_test(grp_sort_by, status=false)
        gkey = ""
        if self.sp?
            case grp_sort_by
            when TwittersController::GRP_SORT::GRP_SORT_ACCESS_W
                w = Util::format_num(self.last_access_datetime_days_elapsed / 7, 1)
                gkey = "ファイルサイズ大&更新頻度高め#{Twitter::TWT_H_SEPARATOR}#{w}週"
            else
                uf = Util::format_num(self.update_frequency, 100, 4)
                gkey = "ファイルサイズ大&更新頻度高め#{Twitter::TWT_H_SEPARATOR}更新頻度#{uf}"
            end
        else
            #prediction_h_ex
            case grp_sort_by
            when TwittersController::GRP_SORT::GRP_SORT_PRED
                p = Util::format_num(self.prediction, 10)
                gkey = %!#{Twitter::TWT_H_SEPARATOR}予測#{p}～!
            when TwittersController::GRP_SORT::GRP_SORT_ACCESS_W
                w = %!#{sprintf("%3d", self.last_access_datetime_days_elapsed / 7)}週!
                p = %!#{Util::format_num(self.prediction, 10)}!
                gkey = %!#{w}#{Twitter::TWT_H_SEPARATOR}#{p}!
            when TwittersController::GRP_SORT::GRP_SORT_ACCESS_W_P
                w = %!#{sprintf("%3d", self.last_access_datetime_days_elapsed / 7)}週!
                p = %!#{Util::format_num(self.prediction, 10)}!
                gkey = %!#{w}#{Twitter::TWT_H_SEPARATOR}#{p}!
            when TwittersController::GRP_SORT::GRP_SORT_R_P
                p = Util::format_num(self.prediction, 10)
                r = Util::format_num(self.rating, 1)
                gkey = %!#{r}#{Twitter::TWT_H_SEPARATOR}#{p}!
            when TwittersController::GRP_SORT::GRP_SORT_R_A
                w = %!#{sprintf("%3d", self.last_access_datetime_days_elapsed / 7)}週!
                r = Util::format_num(self.rating, 1)
                gkey = %!#{r}#{Twitter::TWT_H_SEPARATOR}#{w}!
            when TwittersController::GRP_SORT::GRP_SORT_RATE
                r = Util::format_num(self.rating, 1)
                self.last_access_datetime_days_elapsed / 30
                #gkey = %!#{r}!
                gkey = %!#{self.status}#{Twitter::TWT_H_SEPARATOR}#{r}!
            else
            end
        end
        gkey
    end

    def days_str(daysn)
        daysn = 
        if daysn < 3
            month_n = Util::format_num(daysn, 1)
            month_s = %!1.#{month_n}日!
            p_unit = 5
        elsif daysn < 30
            month_n = Util::format_num(daysn / 7, 1)
            month_s = %!5.#{month_n}週!
            p_unit = 5
        elsif daysn < 365
            month_n = Util::format_num(daysn / 30, 1)
            month_s = %!8.#{month_n}ヶ月!
            p_unit = 30
        else
            month_n = Util::format_num(daysn / 365, 1)
            month_s = %!9.#{month_n}年!
            p_unit = 60
        end

        p = Util::format_num(self.prediction, p_unit)
        "#{month_s}～:予測#{p}件～"
    end

    def a1o_auto_group_key_xx(e, hide_within_days, rating_gt, sort_by)
        detail = true
        case self.status
        when Twitter::TWT_STATUS::STATUS_PATROL
            case sort_by
            when TwittersController::SORT_BY::SORT_PRED_DESC
                gkey = ""
            when TwittersController::SORT_BY::SORT_ACCESS_O2N
                gkey = ""
            when TwittersController::SORT_BY::TODO_CNT
                if self.sp?
                    gkey = "ファイルサイズ大&更新頻度高め"
                    detail = false
                else
                    gkey = sprintf("残:%3d件", e.todo_cnt)
                end
            when TwittersController::SORT_BY::TOTAL_CNT
                gkey = sprintf("全:%3d件", e.url_cnt)
            else
                gkey = ""
            end
            
            gkey += self.a1o_auto_group_key(5, false) if detail
            gkey
        when "", nil
            daysn = self.last_access_datetime_days_elapsed

            d = 60
            if daysn < d
                pxv = "09.未設定|#{d / 30}ヶ月以内"
            else
                file_num_s = Util::format_num(self.filenum, 25)

                #todo_cnt_str = sprintf("残:%3d件", e.todo_cnt)
                todo_cnt_str = "残:" +  Util::format_num(e.todo_cnt, 3) + "件↑"
                if self.pxvid.presence
                    pxv = %!05.[#{file_num_s}ファイル]pxvあり<#{todo_cnt_str}>!
                else
                    pxv = %!08.[#{file_num_s}ファイル]pxvなし<#{todo_cnt_str}>!
                end
            end

            t = Util::format_num(e.todo_cnt, 3)
            p = days_str(daysn)

            #gkey = pxv + TWT_H_SEPARATOR + %!#{t}件～|! + p
            gkey = pxv + TWT_H_SEPARATOR + p
        else
            #self.group_key2(hide_within_days, rating_gt)
            %!00.#{self.drawing_method}#{TWT_H_SEPARATOR}#{self.status}!
        end
    end

    def url_cnt_str()
        if self.url_list
            unit = 1
            number = self.url_list.todo_cnt
            w = Util::format_num(number, unit, 2)
            %![残#{w}件]!
        else
            ""
        end
    end

    def group_key_hoge(grp_spec, prefix="")
        case self.drawing_method
        when DRAWING_METHOD::DM_AI
            if self.unaccessible_url_cnt and self.unaccessible_url_cnt > 0
                if self.url_list and self.url_list.todo_cnt > 0 and self.sp? == false
                    r_s = Util::format_num(self.rating, 1)
                    #gkey_work = "アクセス不可あり:残件#{self.url_list.todo_cnt}件" + TWT_H_SEPARATOR + "#{r_s}"
                    dm = %!995.AI(アクセス不可あり)!
                    grp_key = %!#{prefix}[#{dm}]#{TWT_H_SEPARATOR}【#{r_s}】!
                    #grp_key = %!#{prefix}[#{dm}]【#{r_s}】#{TWT_H_SEPARATOR}!
                    return grp_key
                else
                    #r_s = Util::format_num(self.rating, 1)
                    #gkey_work = "アクセス不可あり" + TWT_H_SEPARATOR + "#{r_s}"
                    dm = %!980.AI!
                end
            else
                dm = %!980.AI!
            end
        when DRAWING_METHOD::DM_HAND
            u_str = url_cnt_str
            return %!#{prefix}[910.#{drawing_method}]#{u_str}#{TWT_H_SEPARATOR}.!
        when DRAWING_METHOD::DM_3D, DRAWING_METHOD::DM_REPRINT
            u_str = url_cnt_str
            return %!#{prefix}[905.その他]#{u_str}#{TWT_H_SEPARATOR}#{drawing_method}!
        when "", nil
            p = Util::format_num2(self.prediction, 15)
            daysn = self.last_access_datetime_days_elapsed
            #return %![998.未設定]#{TWT_H_SEPARATOR}#{daysn/30}ヶ月|#{p}件|#{daysn/7}週!
            u_str = url_cnt_str
            if (self.filenum||0) < 10
                return %!#{prefix}[998.未設定] ファイル少ない#{u_str}#{TWT_H_SEPARATOR}#{daysn/7}週|#{p}件~!
            else
                return %!#{prefix}[998.未設定]#{u_str}#{daysn/30}ヶ月#{TWT_H_SEPARATOR}#{daysn/7}週|#{p}件~!
            end
        else
            dm = %!900.#{drawing_method}!
        end

        case status
        when Twitter::TWT_STATUS::STATUS_PATROL
            #key = self.group_spec("{az}#{TWT_H_SEPARATOR}評価{r}")
            key = self.group_spec(grp_spec)
            result = %![#{dm}]#{key}!
        else
            if key
            else
                if status.presence
                    key = status
                else
                    key = ""
                end
            end
            result = %!#{dm}#{TWT_H_SEPARATOR}#{key}!
        end
        %!#{prefix}#{result}!
    end

    def group_key()

        case self.drawing_method
        when DRAWING_METHOD::DM_HAND
            if self.pxvid
                dm = %!970.手(pxvあり)!
            else
                dm = %!975.手!
            end
        when DRAWING_METHOD::DM_AI
            dm = %!980.AI!
        when DRAWING_METHOD::DM_3D, DRAWING_METHOD::DM_REPRINT
            return %!910.その他#{TWT_H_SEPARATOR}#{drawing_method}!
        when "", nil
            daysn = self.last_access_datetime_days_elapsed
            if daysn > 90
                dm = %!998.未設定(古め)!
            else
                dm = %!999.未設定(最近)!
            end

            if self.pxvid
                dm += "pxvあり"
            else
                dm += "pxvなし"
            end

            key = days_str(daysn)
        else
            dm = %!990.#{drawing_method}!
        end

        case status
        when Twitter::TWT_STATUS::STATUS_PATROL
            #r = Util::format_num(self.rating, 5)
            #key = %!999.#{a1o_auto_group_key(3, false)}!
            #r = 999
            #key = %!評価#{r}～.#{a1o_auto_group_key(5, false)}!

            #key = a1o_auto_group_key(5, false)
            key = self.group_spec("評価{r}#{Twitter::TWT_H_SEPARATOR}{az}")
        else
            key = status unless key
        end

        %!#{dm}#{TWT_H_SEPARATOR}#{key}!
    end

    def self.access_str(lad_n)
        tbl = [
            1,
            3,
            7,
            14,
            20,
            30,
        ]

        i = 0
        tbl.each do |x|
            i += 1
            if lad_n < x
                return "#{tbl.size - i}:#{x}日以内"
            end
        end

        month = lad_n / 30
        return "0:(#{99 - month})#{month}ヶ月"
    end

    def group_key2(hide_within_days, rating_gt)
        
        if created_at_day_num > 60
            created_at_str = "0旧"
        else
            created_at_str = "1新"
        end

        accs = ""

        rating_w = rating||0
        if rating_w >= rating_gt * 1.1
            rat_str = "0V高"
        elsif rating_w >= rating_gt * 1.05
            rat_str = "1高"
        elsif rating_w >= rating_gt
            rat_str = "5中"
        else
            rat_str = "9低"
        end

        accs_rec = Twitter::access_str(last_access_day_num)
        if last_access_day_num < 1
            top_s = "9:今日"
        elsif last_access_day_num < 7
            top_s = "8:今週"
        elsif last_access_day_num > 360
            top_s = "0:大昔"
        elsif last_access_day_num > 30
            top_s = "1:昔"
        else
            top_s = "2:中間"
        end

        if self.select_cond_aio(0)
            obj = "0対象"
            pred_str = ""
        else
            obj = "1対象外"
            if prediction >= 50
                pred_str = "0かなり多い"
            elsif prediction >= 40
                pred_str = "1多"
            elsif prediction >= 30
                pred_str = "2多め"
            elsif prediction >= 20
                pred_str = "3若干多め"
            elsif prediction >= 10
                pred_str = "4中"
            elsif prediction >= 5
                pred_str = "8少"
            else
                pred_str = "9極少"
            end
        end

        if self.status == Twitter::TWT_STATUS::STATUS_PATROL
            [
                top_s,
                rat_str,
                self.status||"",
                self.drawing_method||"",
                obj,
                accs_rec,
                pred_str,
                created_at_str,
            ].join("-")
        else
            [
                self.drawing_method||"",
                TWT_H_SEPARATOR,
                self.status||"",
            ].join("-")
        end
    end

    def self.url_list_work_to_hash(url_list_work, hide_within_days, rating_gt, sort_by)
        hash = {}
        hash = url_list_work.group_by {|x|
            e = x[0]
            twt = x[1]
            twt.a1o_auto_group_key_xx(e, hide_within_days, rating_gt, sort_by)
        }
        hash.sort_by {|k,v| k}.reverse.to_h
    end

    TwtValStruct = Struct.new(:max_dayn, :max_interval, :min_interval)

    C_VAL_TBL = [
        #r    d   n
        [95, [  7, 22,  0]],
        [90, [ 14, 25,  0]],
        [89, [ 19, 30,  3]],
        [88, [ 22, 33,  4]],
        [87, [ 24, 40,  5]],
        [86, [ 26, 45,  6]],
        [85, [ 29, 50,  7]],
        [84, [ 32, 75, 14]],
        [83, [ 38, 99, 28]],
=begin
        [82, [ 40, 60,14]],
        [80, [ 60, 66,21]],
        [78, [120,100,30]],
        [75, [180,200,40]],
        [86, [ 60, 66, 4]],
        [84, [ 90, 88, 4]],
=end
        [ 0, [  0,  0, 0]],
    ]

    def cnfg_tbl
        self.class.find_config_by_val(self.rating)
    end

    def max_daysn
        tbl = cnfg_tbl
        #STDERR.puts %!#{self.rating}:#{tbl}!
        daysn = tbl[1][0]
        daysn
    end

    def self.find_config_by_val(val)
        C_VAL_TBL.find {|row| (val||0) >= row[0]}
    end

    def interval_exceeded?(use_cnst_tbl = false)
        if self.min_interval
            if self.last_access_day_num < self.min_interval
                STDERR.puts %!指定期間内のため非表示:#{self.last_access_day_num} < #{self.min_interval} [#{self.twtname}(@#{self.twtid})]!
                return false
            end
        end

        if self.max_interval
            #STDERR.puts %!#{self.last_access_day_num} <> #{self.max_interval} [#{self.twtname}(#{self.twtid})]!
            if self.last_access_day_num >= self.max_interval
                return true
            end
        end

        if use_cnst_tbl
            set = cnfg_tbl
            daysn = set[1][0]
            if daysn > 0 and self.last_access_day_num >= daysn
                return true
            else
                #STDERR.puts %!#{self.last_access_day_num} <> #{daysn} [#{self.twtname}(#{self.twtid})]!
            end
        end

        if self.fetch_pred_n
            if self.prediction >= self.fetch_pred_n
                return true
            end
        end
        
        if use_cnst_tbl
            unless set
                set = cnfg_tbl
            end

            predn = set[1][1]
            if predn > 0 and self.prediction >= predn
                return true
            else
            end
        end

        false
    end

    def min_interval_exceeded?
        if self.min_interval
            #STDERR.puts %!#{self.last_access_day_num} <> #{self.min_interval} [#{self.twtname}(#{self.twtid})]!
            if self.last_access_day_num < self.min_interval
                return false
            end
        else
            set = cnfg_tbl
            daysn = set[1][2]
            if self.last_access_day_num < daysn
                return false
            end
        end

        interval_exceeded?(true)
    end
end

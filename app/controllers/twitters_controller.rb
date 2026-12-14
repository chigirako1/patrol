class TwittersController < ApplicationController
  before_action :set_twitter, only: %i[ show edit update destroy ]

  TMP_RATING = 87

  module ModeEnum
    MODE_UNASSOCIATED_TWT_ACNT = '未紐づけTWTアカウント' #PXV DBにはTWT IDが登録されているがTWT DBにはPXV IDが登録されていない
    MODE_ALL_IN_ONE = 'all in one'
    MODE_ALL_IN_1 = 'all in 1'
    MODE_HIGH_PRIORITY = '優先'
    MODE_SPEC_NON_DISP = '非表示指定'
    MODE_ALL = 'all'
    MODE_FILE = 'file'
    MODE_URL_TXT = 'url txt'
    MODE_PATROL = 'patrol'
    MODE_STATS = 'stats'
    MODE_SEARCH = "search"
    MODE_FILESIZE = "filesize"
    MODE_NEW_UL_NO_ACCESS = "ファイル更新のみあり"
  end

  module FileEnum
    FILE_TWEET = "<tweet>"
    FILE_SP_CHK = "<sp_chk>"
    FILE_VID_CHK = "<vid_chk>"
  end

  module SORT_BY
    SORT_ID = "id"

    SORT_PRIORITY_DES = "優先"

    SORT_PRED_DESC = "予測▽順"
    SORT_PRED_ASC = "予測△順"

    R_PRED_ASC = "評価/予測△順"
    R_PRED_DESC = "評価/予測▽順"

    R_ACCESS = "評価/アクセス日順（旧→新）"
    
    SORT_ACCESS_O2N = "アクセス日順（旧→新）"
    SORT_ACCESS_N2O = "アクセス日順（新→旧）"

    ACCESS_W = "アクセス日(週)順（旧→新）"
    M_R_ACCESS_W_PRED_A = "月/評価/アクセス週順（旧→新）/予測△昇順"
    R_ACCESS_W_PRED_A = "評価/アクセス週順（旧→新）/予測△昇順"
    R_ACCESS_W_PRED_D = "評価/アクセス週順（旧→新）/予測▽降順"
    ACCESS_W_PRED_A = "アクセス週順（旧→新）/予測△昇順"
    
    SORT_ACCESS_M_PRED_DESC = "アクセス順(月)（旧→新）/予測▽降順"
    SORT_ACCESS_Z_R = "アクセス順(月/週/日)（旧→新）/評価"
    SORT_ACCESS_Z_R_PRED_A = "アクセス順(月/週/日)（旧→新）/評価/予測△昇順"

    RATING = "rating"

    FILENUM_DSC = "ファイル数▽降順"
    FILENUM_ASC = "ファイル数△昇順"
    R_FILENUM_ASC = "評価/ファイル数△順"

    SORT_CREATE = "登録日順(旧→新)"
    SORT_REGISTERED_DESC = "登録日順(新→旧)"
    R_SORT_REGISTERED_DESC = "評価/登録日順(新→旧)"

    SORT_FILESIZZE_DSC = "ファイルサイズ(▽降順)"
    SORT_POST_DATE_O2N = "公開日順(旧→新)"

    SORT_POINT = "ポイント"

    TODO_CNT = "todo_cnt"
    TOTAL_CNT = "total_cnt"
  end

  module GRP_SORT
    GRP_SORT_NONE = "(なし)"
    GRP_SORT_PRED = "予測△順"
    GRP_SORT_PRED_DESC = "予測▽順"
    GRP_SORT_UL_FREQ = "更新頻度"

    GRP_SORT_ACCESS = "アクセス日順"
    GRP_SORT_ACCESS_W = "アクセス日順(週)"
    GRP_SORT_ACCESS_W_P = "アクセス日順(週)|予想数順"

    GRP_SORT_R_A_P = "評価|アクセス日|予想数順"
    GRP_SORT_R_A = "評価|アクセス日"#"評価|アクセス日||予想数順"
    GRP_SORT_R_P = "評価||予想数順"
    GRP_SORT_RATE = "評価順"
    GRP_SORT_UL = "投稿日順"
    GRP_SORT_REGISTERED = "登録日順"
    GRP_SORT_UL_ACCESS = "投稿日とアクセス日の差順"
    GRP_SORT_NO_UPDATE = "更新なし"
    GRP_SORT_DEL = "削除"

    #
    GRP_SORT_AUTO = "(auto)"
    GRP_SORT_SPEC = "(指定)"

    #
    GRP_SPLIT_STR = "|"
  end

  GRP_SPC_T_DM = "[{dm}]"
  GRP_SPC_T_RR_S_AZ = "{interval}{rr}#{Twitter::TWT_H_SEPARATOR}{az}"
  #GRP_SPC_T_U_R_AZ_S_R = "{interval7}{[残url_cnt件]}【{r5}~】{az}#{Twitter::TWT_H_SEPARATOR}【{r}】"
  GRP_SPC_T_U_R_AZ_S_R = "{interval7}{[残url_cnt件]}【{r4}~】{az}#{Twitter::TWT_H_SEPARATOR}{px15}~"
  GRP_SPC_T_U_R_PX_AZ = "{interval7}{[残url_cnt件]}【{r4}~】{px15}件~#{Twitter::TWT_H_SEPARATOR}{az}"
  GRP_SPC_T_U_R_PX_R = "{interval7}{[残url_cnt件]}【{r4}~】{px15}件~#{Twitter::TWT_H_SEPARATOR}【{r}】"
  GRP_SPC_T_URL_RA_PX = "{interval7}{[残url_cnt件]}【{r}】#{Twitter::TWT_H_SEPARATOR}{px15}件~"

  class TwtParams
    attr_accessor :mode,
      :cond_or,
      :num_of_disp,
      :select_max,
      :hide_within_days,
      :force_disp_day,
      :filename,
      :created_at,
      :last_post_dt,
      :rating_gt,
      :rating_lt,
      :sort_by,
      :step,
      :ul_freq,
      :prm_filenum,
      :prm_filesize,
      :pred_cond_gt,
      :param_status,
      :param_target,
      :param_grp_sort_by,
      :param_grp_sort_spec,
      :prm_todo_cnt,
      :no_pxv,
      :ex_sp,
      :disp_tab_target,
      :thumbnail

    def initialize(params)
      @mode = Util::get_param_str(params, :mode, "id")
      @sort_by = Util::get_param_str(params, :sort_by)
      @param_target = Util::get_param_str(params, :target)
      @param_status = Util::get_param_str(params, :status)
      @param_grp_sort_by = Util::get_param_str(params, :grp_sort_by)
      @param_grp_sort_spec = Util::get_param_str(params, :grp_sort_spec)
      @filename = Util::get_param_str(params, :filename)
      @disp_tab_target = Util::get_param_str(params, :disp_tab_target)

      @prm_filenum = Util::get_param_num(params, :pfilenum)
      @prm_filesize = Util::get_param_num(params, :pfilesize) * 1024
      @pred_cond_gt = Util::get_param_num(params, :pred)
      @select_max = Util::get_param_num(params, :select_max)
      if @select_max > 0
       num_of_disp_deflt = 20
      else
        num_of_disp_deflt = 10
      end
      @num_of_disp = Util::get_param_num(params, :num_of_disp, num_of_disp_deflt)
      @hide_within_days = Util::get_param_num(params, :hide_within_days)
      @force_disp_day = Util::get_param_num(params, :force_disp_day)
      @created_at = Util::get_param_num(params, :created_at)
      @last_post_dt = Util::get_param_num(params, :last_post_dt)
      @rating_gt = Util::get_param_num(params, :rating)
      @rating_lt = Util::get_param_num(params, :rating_lt)
      @step = Util::get_param_num(params, :step, 3)
      @ul_freq = Util::get_param_num(params, :ul_freq)
      @prm_todo_cnt = Util::get_param_num(params, :todo_cnt)

      @cond_or = Util::get_param_bool(params, :cond_or)
      @no_pxv = Util::get_param_bool(params, :no_pxv)
      @ex_sp = Util::get_param_bool(params, :ex_sp)
      @thumbnail = Util::get_param_bool(params, :thumbnail)
    end
  end

  # GET /twitters or /twitters.json
  def index
    twt_params = TwtParams.new(params)
    mode = twt_params.mode
    @num_of_disp = twt_params.num_of_disp
    force_disp_day = twt_params.force_disp_day
    @hide_within_days = twt_params.hide_within_days
    #created_at = twt_params.created_at
    rating_gt = twt_params.rating_gt
    rating_lt = twt_params.rating_lt
    sort_by = twt_params.sort_by
    step = twt_params.step
    ul_freq = twt_params.ul_freq
    param_target = twt_params.param_target
    param_grp_sort_by = twt_params.param_grp_sort_by
    #param_grp_sort_spec = twt_params.param_grp_sort_spec
    #prm_todo_cnt = twt_params.prm_todo_cnt
    #no_pxv = twt_params.no_pxv
    @thumbnail = twt_params.thumbnail
    
    if true
      sql_query = "LEFT OUTER JOIN artists ON twitters.twtid = artists.twtid"
    else
      sql_query = "LEFT OUTER JOIN artists ON UPPER(twitters.twtid) = UPPER(artists.twtid)"
    end
    
    if mode == TwittersController::ModeEnum::MODE_SEARCH
      target_col = params[:target_col]
      target_col = Twitter::SEARCH_TARGET::AUTO unless target_col
      match_method = params[:match_method]#Twitter::MATCH_METHOD::AUTO
      match_method = Twitter::MATCH_METHOD::AUTO unless match_method
      
      col, word = Twitter.looks(target_col, params[:search_word], match_method)
      #p col
      #p word
      twitters = Twitter.joins(
        sql_query
      ).select("artists.id AS artist_id,
            artists.pxvid AS artist_pxvid,
            twitters.twtid AS twitter_twtid,
            artists.twtid AS artist_twtid,
            artists.status AS artist_status,
            artists.rating AS artist_rating,
            artists.last_access_datetime AS artists_last_access_datetime,
            artists.*, twitters.*")
      if col
        twitters = twitters.where(col, word)
      else
        twitters = twitters.where(word)
      end
      #puts twitters.size
      #if 
      #twitters = twitters.where(col, word)
      #@twitters_total_count = twitters.count
      #puts twitters.size
    else
      twitters = Twitter.joins(
        sql_query
      ).select("artists.id AS artist_id,
            artists.pxvid AS artist_pxvid,
            artists.status AS artist_status,
            artists.rating AS artist_rating,
            artists.last_access_datetime AS artists_last_access_datetime,
            artists.last_ul_datetime AS artists_last_ul_datetime,
            artists.*, twitters.*")
    end

    if twt_params.created_at != 0
      twitters = twitters.select {|x|
          delta = Util::get_date_delta(x.created_at);
          delta <= twt_params.created_at
        }
    end

    twitters_bak = twitters

    if twt_params.no_pxv
      twitters = twitters.select {|x|
        !(x.pxvid.presence) and
        #(x.artist_pxvid == nil or x.artist_status == "長期更新なし" or x.artist_status == "半年以上更新なし")
        (x.artist_pxvid == nil or
        x.artist_status == ArtistsController::Status::LONG_TERM_NO_UPDATS or
        x.artist_status == ArtistsController::Status::SIX_MONTH_NO_UPDATS)
      }
    end

    STDERR.puts %!mode=#{mode}!
    case mode
    when TwittersController::ModeEnum::MODE_NEW_UL_NO_ACCESS
      twitters = index_mode_new_file_no_acces(twitters, twt_params)
      @twitters_group = twt_group_by(twitters, twt_params.param_grp_sort_by, twt_params.param_grp_sort_spec)
      @twitters_total_count = @twitters_group.sum {|k,v| v.count}
      return
    when TwittersController::ModeEnum::MODE_FILESIZE
      twitters = index_mode_filesize(twitters, twt_params)
      @twitters_group = twt_group_by(twitters, twt_params.param_grp_sort_by, twt_params.param_grp_sort_spec)
      @twitters_total_count = @twitters_group.sum {|k,v| v.count}
      return
    when TwittersController::ModeEnum::MODE_UNASSOCIATED_TWT_ACNT
      unassociated_twt_screen_names = Twitter::unassociated_twt_screen_names()
      twitters = twitters.select {|x| unassociated_twt_screen_names.include?(x.twtid)}
      @twitters_group = {}
      @twitters_group[mode] = twitters
      return
    when TwittersController::ModeEnum::MODE_HIGH_PRIORITY, TwittersController::ModeEnum::MODE_SPEC_NON_DISP
      group_list = []
      tmp = twitters
      group = index_high_priority(tmp, twt_params, mode == TwittersController::ModeEnum::MODE_HIGH_PRIORITY)
      group_list << group

      @twitters_group = group_list[0].merge(*group_list)
      #@twitters_total_count = @twitters_group.sum {|k,v| v.count}
      return
    when TwittersController::ModeEnum::MODE_ALL_IN_1
      group_list = []
      tmp = twitters
      group = index_all_in_1(tmp, params, twt_params)
      group_list << group

      group = index_unset(twitters_bak, 30, twt_params.hide_within_days)
      group_list << group

      @twitters_group = group_list[0].merge(*group_list)
      #@twitters_group = group
      @twitters_total_count = @twitters_group.sum {|k,v| v.count}

      do_puts = false
      if do_puts
        @twitters_group.each do |k,v|
          v.each do |x|
            puts %!#{x.twtname}(@#{x.twtid})!
          end
        end
      end
      return
    when TwittersController::ModeEnum::MODE_ALL_IN_ONE
      @twitters_group, @twitters_total_count = index_all_in_one_m(twitters, params)
      return
    when "同一"
      dup_ids = []
      twtids = Twitter.select('twtid')
      h = twtids.chunk {|x| x.twtid.upcase}
      h.each do |k,v|
        #puts %!#{k}|#{v}!
        if v.size > 1
          STDERR.puts %!dup="#{k}"!
          dup_ids << k
        end
      end
      STDERR.puts %!#{dup_ids}!
      twitters = twitters.select {|x| dup_ids.include?(x.twtid.upcase)}
      @twitters_group = {}
      @twitters_group[""] = twitters
      return
    when "id"
      if rating_gt != 0
        twitters = twitters.select {|x| x.rating == nil or x.rating >= rating_gt}
      elsif rating_gt == 0
        twitters = twitters.select {|x| x.rating == nil or x.rating == rating_gt}
      end

      twitters = index_sort(twitters, twt_params)

      if twt_params.pred_cond_gt != 0
        if force_disp_day == 0
          twitters = twitters.select {|x| x.prediction >= twt_params.pred_cond_gt}
        else
          twitters = twitters.select {|x| x.prediction >= twt_params.pred_cond_gt or !x.last_access_datetime_p(force_disp_day)}
        end
      end
      
      if params[:target] != nil and params[:target] == ""
        twitters = twitters.select {|x| x.drawing_method == params[:target] or x.drawing_method == nil}
        if twt_params.hide_within_days > 0
          twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
        else
          twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
        end
        #@twitters_group = {}
        #@twitters_group[""] = twitters
        @twitters_group = twitters.group_by {|x| %!#{x.status}!}
      else
        @twitters_group = twitters.group_by {|x| %!#{x.status}:#{x.drawing_method}! }
      end
      return
    when "pxv_search"
      #@num_of_disp = 30
      twitters = twitters.select {|x| x.pxvid.presence and x.artist_pxvid == nil }
      twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      twitters = twitters.sort_by {|x| [x.id]}.reverse
      @twitters_group = {}
      @twitters_group[""] = twitters
      return
    when "access"
      twitters = twitters.sort_by {|x| [x.last_access_datetime]}.reverse
    when "rating_nil"
      #@num_of_disp = 30
      twitters = twitters.select {|x| x.rating == nil}
      twitters = twitters.sort_by {|x| [x.last_access_datetime]}.reverse
      @twitters_group = twitters.group_by {|x| x.rating}
    when "dl_nil"
      twitters = twitters.select {|x| x.last_dl_datetime == nil}
    when TwittersController::ModeEnum::MODE_PATROL, TwittersController::ModeEnum::MODE_STATS
      if twt_params.ex_sp
        twitters = twitters.select {|x| !x.sp?}
      end

      twitters = twitters.select {|x| x.drawing_method != nil}
      if mode == TwittersController::ModeEnum::MODE_PATROL
        twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
      elsif mode == TwittersController::ModeEnum::MODE_STATS
      else
        twitters = twitters.select {|x|
          x.status == Twitter::TWT_STATUS::STATUS_NO_UPDATE_LT or #"長期更新なし" or
          x.status == Twitter::TWT_STATUS::STATUS_NO_UPDATE_IM #"最近更新してない？" #or
          #x.status == "削除" or
          #x.status == "存在しない" or
          #x.status == "凍結" or
          #x.status == "別アカウントに移行" or
          #x.status == "アカウントID変更"
        }
      end
      twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      #twitters = twitters.select {|x| x.get_date_delta(x.last_access_datetime) > 0}
      #twitters = twitters.select {|x| x.id == 1388}
      
      if params[:target].presence
        puts %!target=#{params[:target]}!
        twitters = twitters.select {|x| x.drawing_method == params[:target]}
      else
        twitters = twitters.select {|x| x.drawing_method != nil and (x.drawing_method == "AI" or x.drawing_method == "パクリ")}
      end

      if twt_params.pred_cond_gt != 0
        if force_disp_day == 0
          twitters = twitters.select {|x| x.prediction >= twt_params.pred_cond_gt}
        else
          twitters = twitters.select {|x| x.prediction >= twt_params.pred_cond_gt or !x.last_access_datetime_p(force_disp_day)}
        end
      end

      if rating_gt != 0
        twitters = twitters.select {|x| x.rating == nil or x.rating >= rating_gt }
      end

      if rating_lt != 0
        puts %!xyx #{twitters.size}!
        twitters = twitters.select {|x| x.rating == nil or x.rating <= rating_lt }
        puts %!xyy #{twitters.size} (#{rating_lt})!
      end

      twitters = index_sort(twitters, twt_params)

      @twitters_total_count = twitters.size
      twitters = twitters.first(@num_of_disp)#limit(@num_of_disp)#offset(3)
    when "hand"
      twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
      twitters = twitters.select {|x| x.drawing_method != nil and (x.drawing_method == "手描き")}
      if rating_gt != 0
        twitters = twitters.select {|x| x.rating != nil and x.rating >= rating_gt }
      end
      if params[:ex_pxv].presence and params[:ex_pxv] == "true"
        twitters = twitters.select {|x|
          artists_last_access_dayn = Util::get_date_delta(x.artists_last_access_datetime);
          !x.artists_last_ul_datetime.presence or
          (Util::get_date_delta(x.artists_last_ul_datetime) > 90 and
          artists_last_access_dayn > 90 )
        }
      end
      #twitter.artist_status
      #twitters = twitters.select {|x| x.drawing_method != nil and (x.drawing_method == "手描き")}

      twitters = twitters.select {|x|
        !(x.pxvid.presence) or
        (x.last_ul_datetime.presence and Util::get_date_delta(Date.parse(x.last_ul_datetime).to_s) > 60)#last_post_datetime???
      }

      twitters = twitters.sort_by {|x| [-x.prediction, x.last_access_datetime]}
    when "no_pxv"
      twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
      twitters = twitters.select {|x| x.drawing_method != nil and (x.drawing_method == "手描き")}
      if rating_gt != 0
        twitters = twitters.select {|x| x.rating != nil and x.rating >= rating_gt }
      end
      twitters = twitters.select {|x| x.drawing_method != nil and (x.drawing_method == "手描き")}

      twitters = twitters.select {|x|
        x.artists_last_ul_datetime != nil and
        Util::get_date_delta(x.artists_last_ul_datetime) > 60 and
        Util::get_date_delta(x.artists_last_access_datetime) > 30
      }
      
      twitters = twitters.sort_by {|x| [-x.prediction, x.last_access_datetime]}
    when "未設定"
      twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      twitters = twitters.select {|x| !(x.drawing_method.presence) }
      #twitters = twitters.sort_by {|x| [-x.prediction, x.last_access_datetime, (x.last_ul_datetime || "2000-01-01")]}
      #twitters = twitters.sort_by {|x| [x.last_access_datetime, (x.last_ul_datetime || "2000-01-01")]}.reverse
      twitters = twitters.sort_by {|x| [-(x.artist_pxvid || 0), x.last_access_datetime, (x.last_ul_datetime || "2000-01-01")]}.reverse
      @twitters_group = twitters.group_by {|x| x.status}
      return
    #when TwittersController::ModeEnum::MODE_URL_TXT #"file"と一緒？
    when TwittersController::ModeEnum::MODE_FILE
      if param_target
        target_list = param_target.split("|")
        #twitters = twitters.select {|x| x.drawing_method == params[:target] || x.drawing_method == nil}
        twitters = twitters.select {|x| target_list.include?(x.drawing_method)}
      end

      twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      if rating_gt != 0
        twitters = twitters.select {|x| x.rating == nil or x.rating == 0 or x.rating >= rating_gt }
      end
      #twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}

      #pxv_id_list, twt_urls, misc_urls = UrlTxtReader::get_url_list([], false)
      #known_ids = twt_urls.keys

      filename = twt_params.filename
      known_twt_url_list, _ = Twitter::url_list(filename)
      @url_list_summary = Tweet::url_list_summary(known_twt_url_list)

      # if params[:todo_cnt].presence
      #   todo_cnt = params[:todo_cnt].to_i
      # else
      #   todo_cnt = 0
      # end
      known_ids = @url_list_summary.map {|x| x.screen_name if x.todo_cnt >= twt_params.prm_todo_cnt}.compact
      twitters = twitters.select {|x| known_ids.include?(x.twtid) }
      
      twitters = twitters.sort_by {|x| [-(x.rating||0), -x.prediction, x.last_access_datetime]}

      if param_grp_sort_by == GRP_SORT::GRP_SORT_AUTO
        url_list_summary_h = @url_list_summary.map {|x| [x.screen_name, x]}.to_h
        @twitters_group = twitters.group_by {|x|
          x.a1o_auto_group_key_xx(url_list_summary_h[x.twtid], twt_params.hide_within_days, rating_gt, sort_by)
        }.sort_by {|k, v| k}.reverse.to_h
      else
        @twitters_group = twt_group_by(twitters, param_grp_sort_by, twt_params.param_grp_sort_spec)
      end
      @twitters_total_count = @twitters_group.sum {|k,v| v.count}
      return
    when ModeEnum::MODE_ALL
      if twt_params.prm_todo_cnt > 0
        #filename = twt_params.filename
        filename = "thisyear"
        known_twt_url_list, _ = Twitter::url_list(filename)
        @url_list_summary = Tweet::url_list_summary(known_twt_url_list)
      end

      case twt_params.filename
      when FileEnum::FILE_TWEET
        #???なんの機能？
        STDERR.puts %!1:#{twitters.size}!
        tweet_ids = Tweet.where.not(screen_name: [nil, ""]).distinct.pluck(:screen_name)
        twitters = twitters.select {|x| tweet_ids.include?(x.twtid)}
        STDERR.puts %!2:#{twitters.size}!
      when FileEnum::FILE_SP_CHK
        STDERR.puts %!1:#{twitters.size}!
        chk_screen_name_list = Util::checking_screen_names.sort.uniq.reject {|str| str.empty?}
        p chk_screen_name_list
        twitters = twitters.select {|x| chk_screen_name_list.include?(x.twtid)}
        STDERR.puts %!2:#{twitters.size}!
      when FileEnum::FILE_VID_CHK
        twt_vid_url_hash = TweetUrl::mov_tweet_group()
        tweet_ids = twt_vid_url_hash.keys
        twitters = twitters.select {|x| tweet_ids.include?(x.twtid)}
      else
      end

      index_mode_all(twitters, twt_params)
      return
    when ModeEnum::MODE_SEARCH
      twitters = index_select_search(twitters, twt_params)
      @twitters_group = twt_group_by(twitters, param_grp_sort_by, twt_params.param_grp_sort_spec)
      @twitters_total_count = @twitters_group.sum {|k,v| v.count}

      if params[:search_word] =~ Twt::TWT_POST_URL_RGX
        screen_name = $1
        tweet_id = $2.to_i
        @twt_pic_path_list = Twt::search_tweet_ex(screen_name, tweet_id)

        tweets = Tweet.where(tweet_id: tweet_id)
        if tweets.presence
          @tweets = tweets
        else
          @searching_tweet_id = [screen_name, tweet_id]
        end
        STDERR.puts %![search] @#{screen_name}/#{tweet_id}\t#{tweets.size}|#{@twt_pic_path_list.size}\t#{@searching_tweet_id}!
      else
        STDERR.puts %![#{params[:search_word]}]!
      end

      return
    else
      #twitt  ers = twitters.select {|x| x.last_dl_datetime.year >= 2023}
      #twitters = twitters.select {|x| x.last_dl_datetime.month >= 11}
    end

    @twitters_group = twt_group_by(twitters, param_grp_sort_by, twt_params.param_grp_sort_spec)
    @twitters_group = @twitters_group.sort_by {|k, v| k || 0}.reverse.to_h
    @twitters_total_count = @twitters_group.sum {|k,v| v.count}
  end

  # GET /twitters/1 or /twitters/1.json
  def show
    test_flg = false
    if test_flg or params[:file_check].presence

      @twt_ids = Twt::get_twt_tweet_ids_from_txts(@twitter.twtid)
      STDERR.puts %!@twt_ids=#{@twt_ids.size}!

      # TODO: スクリーンネーム変更の場合の対応
      old_chk = true
      if old_chk
        if @twitter.old_twtid.presence
          old_twt_ids = Twt::get_twt_tweet_ids_from_txts(@twitter.old_twtid)
          @twt_ids = [@twt_ids, old_twt_ids].flatten.sort
          STDERR.puts %!@twt_ids=#{@twt_ids}!
        end
      end
      force_read_all = true
    elsif (params[:refresh].presence and params[:refresh] == "y")
      force_read_all = true
    else
      force_read_all = false
    end

    twt_params = {}

    @twt_pic_path_list = @twitter.get_pic_filelist(force_read_all)

    @last_access_datetime_bak = @twitter.last_access_datetime

    dn = Util::get_date_delta(@twitter.last_access_datetime)
    if dn > 0 or @twitter.last_access_datetime == nil
      twt_params[:last_access_datetime] = Time.now

      if @twitter.filenum == nil or @twitter.filenum < @twt_pic_path_list.size
        twt_params[:filenum] = @twt_pic_path_list.size
      end
    end

    if twt_params.size > 0
      if @twitter.update(twt_params)
        msg = %!更新 => #{twt_params} @#{@twitter.twtid}(#{@twitter.twtname})!
        Rails.logger.info(msg)
      else
        msg = %!更新失敗 => #{twt_params} @#{@twitter.twtid}(#{@twitter.twtname})!
        Rails.logger.error(msg)
      end
    end
  end

  # GET /twitters/new
  def new
    if params[:twtid].presence
      @twt_pic_path_list = Twt::get_pic_filelist(params[:twtid])
    end
    @twitter = Twitter.new
  end

  # GET /twitters/1/edit
  def edit
  end

  # POST /twitters or /twitters.json
  def create
    @twitter = Twitter.new(twitter_params)

    respond_to do |format|
      if @twitter.save
        format.html { redirect_to twitter_url(@twitter), notice: "Twitter was successfully created." }
        format.json { render :show, status: :created, location: @twitter }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @twitter.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /twitters/1 or /twitters/1.json
  def update
    twtname = params[:twitter][:twtname]
    twtname_mod = Twt::sanitize_filename(twtname.strip)
    if twtname != twtname_mod
      msg = %![update] 置換文字あり："#{twtname}" => "#{twtname_mod}"!
      Rails.logger.info(msg)
      params[:twitter][:twtname] = twtname_mod
    end

    if params[:twitter][:rating] and @twitter.rating != params[:twitter][:rating].to_i
      if @twitter.change_history.presence
        prev_val = @twitter.change_history
      else
        prev_val = @twitter.rating
      end
      c_history = %!#{prev_val}=>#{params[:twitter][:rating]}!
      STDERR.puts %![dbg]#{c_history}!
      params[:twitter][:change_history] = c_history
    end

    params[:twitter][:main_twtid] = Twt::get_screen_name(params[:twitter][:main_twtid])
    params[:twitter][:sub_twtid]  = Twt::get_screen_name(params[:twitter][:sub_twtid])
    params[:twitter][:alt_twtid]  = Twt::get_screen_name(params[:twitter][:alt_twtid])
    params[:twitter][:new_twtid]  = Twt::get_screen_name(params[:twitter][:new_twtid])
    params[:twitter][:old_twtid]  = Twt::get_screen_name(params[:twitter][:old_twtid])

    respond_to do |format|
      if @twitter.update(twitter_params)
        format.html { redirect_to twitter_url(@twitter), notice: "Twitter was successfully updated." }
        format.json { render :show, status: :ok, location: @twitter }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @twitter.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /twitters/1 or /twitters/1.json
  def destroy
    @twitter.destroy

    respond_to do |format|
      format.html { redirect_to twitters_url, notice: "Twitter was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_twitter
      @twitter = Twitter.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def twitter_params
      params.require(:twitter).permit(:twtid,
        :twtname, :filenum, :recent_filenum, :last_dl_datetime,
        :earliest_dl_datetime, :last_access_datetime,
        :comment, :remarks, :status, :pxvid,
        :drawing_method,
        :warning,
        :alt_twtid,
        :old_twtid,
        :rating,
        :r18,
        :update_frequency,
        :last_post_datetime,
        :sensitive,
        :private_account,
        :reverse_status,
        :new_twtid,
        :sub_twtid,
        :main_twtid,
        :latest_tweet_id,
        :oldest_tweet_id,
        :pinned_tweet_id,
        :zipped_at,
        :change_history,
        :filesize,
        :video_cnt,
        :min_interval,
        :max_interval,
        :fetch_pred_n,
        :disp_tab_target,
        :ban_status,
        :fetch_priority,
        :hit_rate,
        :resolution,
        :sense_point
        )
    end

    def index_select_search(twitters, twt_params)
      if twt_params.rating_gt > 0
        twitters = twitters.select {|x| (x.rating||0) >= twt_params.rating_gt}
      end

      if twt_params.prm_filesize >= 0
        twitters = twitters.select {|x| (x.filesize||0) >= twt_params.prm_filesize}
      else
        twitters = twitters.select {|x| (x.filesize||0) <= -twt_params.prm_filesize}
      end
      
      if twt_params.param_status.presence
        twitters = twitters.select {|x| x.status == twt_params.param_status}
      end

      twitters = twitters.select {|x| x.drawing_method == twt_params.param_target} if twt_params.param_target != ""
      twitters
    end

    def index_select(twitters, twt_params)
      STDERR.puts %!index_select()0:#{twitters.size}!

      if twt_params.param_status.presence
        case twt_params.param_status
        when Twitter::TWT_STATUS::STATUS_UNSET
          twitters = twitters.select {|x| x.status == nil or x.status == ""}
        when Twitter::TWT_STATUS::STATUS_CHECK
          twitters = twitters.select {|x| x.update_chk?}
        else
          twitters = twitters.select {|x| x.status == twt_params.param_status}
        end
      end
      STDERR.puts %!index_select()sts:#{twitters.size}!

      if twt_params.rating_gt == 0
        twitters = twitters.select {|x| x.unset?}
      else
        #twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
        twitters = twitters.select {|x| (x.rating||0) >= twt_params.rating_gt}
      end
      if twt_params.rating_lt != 0
        twitters = twitters.select {|x| (x.rating||0) <= twt_params.rating_lt}
      end
      STDERR.puts %!index_select()r:#{twitters.size}!

      if twt_params.prm_filenum >= 0
        twitters = twitters.select {|x| (x.filenum||0) >= twt_params.prm_filenum}
      else
        twitters = twitters.select {|x| (x.filenum||0) <= -twt_params.prm_filenum}
      end

      if twt_params.prm_filesize >= 0
        twitters = twitters.select {|x| (x.filesize||0) >= twt_params.prm_filesize}
      else
        twitters = twitters.select {|x| (x.filesize||0) <= -twt_params.prm_filesize}
      end

      twitters = twitters.select {|x| x.drawing_method == twt_params.param_target} if twt_params.param_target != ""

      if twt_params.cond_or and (twt_params.hide_within_days > 0 and twt_params.pred_cond_gt > 0)
        # OR条件
        twitters = twitters.select {|x|
          x.last_access_day_num >= twt_params.hide_within_days or
          x.prediction >= twt_params.pred_cond_gt
        }
      else
        if twt_params.hide_within_days > 0
          twitters = twitters.select {|x| x.last_access_day_num >= twt_params.hide_within_days}
        elsif twt_params.hide_within_days < 0
          twitters = twitters.select {|x| x.last_access_day_num < -(twt_params.hide_within_days)}
        else
        end

        if twt_params.pred_cond_gt < 0
          twitters = twitters.select {|x| x.prediction < -(twt_params.pred_cond_gt)}
        else
          twitters = twitters.select {|x| x.prediction >= twt_params.pred_cond_gt}
        end
      end

      if twt_params.ex_sp
        twitters = twitters.select {|x| !x.sp?}
      end

      if twt_params.ul_freq < 0
        twitters = twitters.select {|x| (x.update_frequency||0) <= -(twt_params.ul_freq)}
      else
        twitters = twitters.select {|x| (x.update_frequency||0) >= (twt_params.ul_freq)}
      end

      if twt_params.disp_tab_target.presence
        STDERR.puts %!index_select()tab:#{twitters.size}\t'#{twt_params.disp_tab_target}'!
        twitters = twitters.select {|x| x.disp_tab_target == twt_params.disp_tab_target}
        STDERR.puts %!index_select()tab:#{twitters.size}!
      end

      if twt_params.prm_todo_cnt > 0
        STDERR.puts %!index_select()todo:#{twitters.size}\t'#{twt_params.prm_todo_cnt}'!
        twitters = twitters.select {|x| x.todo_cnt_chk?(@url_list_summary, twt_params.prm_todo_cnt)}
        STDERR.puts %!index_select()todo:#{twitters.size}!
      end

      twitters
    end

    def index_mode_all(twitters, twt_params)
      twitters = index_select(twitters, twt_params)
      STDERR.puts %!index_mode_all():select:#{twitters.size}!

      if false
        @stats = {}
        @stats = twitters.group_by {|x| x.rating||0}.sort.reverse.to_h.map {|k,v| [k,v.size]}.to_h
      end

      @twitters_total_count = twitters.size
      twitters = index_sort(twitters, twt_params)
      if twt_params.select_max > 0
        twitters = twitters.first(twt_params.select_max)
      end
      
      @twitters_group = twt_group_by(twitters, twt_params.param_grp_sort_by, twt_params.param_grp_sort_spec)
      @twitters_group = @twitters_group.sort_by {|k, v| k || 0}.reverse.to_h
      #@twitters_total_count = @twitters_group.sum {|k,v| v.count}
    end

    def index_mode_new_file_no_acces(twitters, twt_params)
      #twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
      twitters = twitters.select {|x| x.drawing_method == twt_params.param_target}
      twitters = twitters.select {|x| x.last_access_datetime and x.last_post_datetime and x.last_access_datetime < x.last_post_datetime}
      twitters = index_sort(twitters, twt_params)
      twitters
    end

    def index_mode_filesize(twitters, twt_params)
      twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
      twitters = twitters.select {|x| x.drawing_method == twt_params.param_target}
      twitters = twitters.select {|x| x.last_access_day_num >= twt_params.hide_within_days}
      #STDERR.puts %!#{twitters.size}!
      #twitters = twitters.select {|x| x.filesize_huge?}
      twitters = twitters.select {|x| x.sp?}
      #STDERR.puts %!#{twitters.size}!
      twitters = twitters.select {|x| (x.rating||0) >= twt_params.rating_gt}
      twitters = twitters.select {|x| x.prediction >= twt_params.pred_cond_gt}

      if twt_params.ul_freq == 0
      elsif twt_params.ul_freq < 0
        twitters = twitters.select {|x| (x.update_frequency||0) <= -(twt_params.ul_freq)}
      else
        twitters = twitters.select {|x| (x.update_frequency||0) >= (twt_params.ul_freq)}
      end

      twitters = index_sort(twitters, twt_params)
      twitters
    end

    def index_all_in_one_m(twitters, params)
      group_list = []

      if params[:num_of_times].presence
        num_of_times = params[:num_of_times].to_i
      else
        num_of_times = 3
      end
      puts %!num_of_times="#{num_of_times}"!

      if params[:ex_pxv].presence and params[:ex_pxv] == "true"
        tmp = twitters.select {|x|
          x.select_cond_no_pxv
        }
      else
        tmp = twitters
      end

      twitters_bak = twitters

      if true
        rat = [rating_gt - 5, 85].min
        twitters_wk = twitters
        twitters_wk = twitters_wk.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
        twitters_wk = twitters_wk.select {|x| x.drawing_method == params[:target]}
        twitters_wk = twitters_wk.select {|x| (x.rating||0) >= rat }
        twitters_wk = twitters_wk.sort_by {|x| [x.last_access_datetime, -(x.rating||0), -x.prediction]}
        group = {}
        group["xxx(#{rat}):アクセス日順"] = twitters_wk
        group_list << group
      end

      if params[:aio].presence
        keys = params[:aio].split(GRP_SORT::GRP_SPLIT_STR)

        target_hash = {}
        keys.each do |key|
          target_hash[key] = true
        end
      else
        if params[:tgt_access].present?
          target_hash = {}
          key = GRP_SORT::GRP_SORT_ACCESS
          target_hash[key] = true
        end
      end
      STDERR.puts %!target_hash=#{target_hash}!

      num_of_times.times do |cnt|
        group, twitters_total_count = index_all_in_one(tmp, params, twt_params.rating_gt, rating_lt, target_hash)
        if group
          group_list << group
        end
      
        if step > 0
          #rating_lt = rating_gt
          rating_gt -= step
        else
          rating_gt -= step
        end
      end
      @rating_min = rating_gt

      rating_gt += step - 1

      if target_hash == nil
        top = [89, rating_gt].min
        bottom = top - 9
        group_list << routine_group(twitters, params, bottom, top)
      end

      ###
      twitters = twitters_bak
      #tmp = tmp.select {|x| x.select_cond_no_pxv}
      twitters = twitters.select {|x| !(x.pxvid.presence) and x.artist_pxvid == nil or x.artist_status == "長期更新なし" or x.artist_status == "半年以上更新なし"}
      twitters = twitters.select {|x| x.rating == nil or x.rating == 0}

      if false
        twitters2 = twitters.select {|x| x.last_access_datetime_p(-30)}
        twitters2 = twitters2.sort_by {|x| [-x.prediction, x.last_access_datetime]}
        group = {}
        group["未設定"] = twitters2
        group_list << group
      end

      if true
        nday = 30
        twitters_w = twitters.select {|x| !x.last_access_datetime_p(-nday)}
        twitters_w = twitters_w.select {|x| x.status != Twitter::TWT_STATUS::STATUS_NOT_EXIST}
        twitters_w = twitters_w.sort_by {|x| [-x.prediction, x.last_access_datetime]}
        group = {}
        group["未設定 最近(#{nday}d)"] = twitters_w
        group_list << group
      end

      if true
        nday = 90
        twitters_w = twitters.select {|x| !x.last_access_datetime_p(-nday)}
        twitters_w = twitters_w.select {|x| x.filenum||0 > 10}
        twitters_w = twitters_w.select {|x| x.status != Twitter::TWT_STATUS::STATUS_NOT_EXIST}
        twitters_w = twitters_w.sort_by {|x| [-x.prediction, x.last_access_datetime]}
        group = {}
        group["未設定 #{nday}d"] = twitters_w
        group_list << group
      end

      if true
        nday = 180
        twitters_w = twitters.select {|x| !x.last_access_datetime_p(-nday)}
        twitters_w = twitters_w.select {|x| x.filenum||0 > 10}
        twitters_w = twitters_w.select {|x| x.status != Twitter::TWT_STATUS::STATUS_NOT_EXIST}
        twitters_w = twitters_w.sort_by {|x| [-x.prediction, x.last_access_datetime]}
        group = {}
        group["未設定 #{nday}d"] = twitters_w
        group_list << group
      end

      if true
        nday = 90
        twitters_w = twitters
        twitters_w = twitters_w.select {|x| !x.last_access_datetime_p(-(nday))}
        twitters_w = twitters_w.select {|x| !x.last_access_datetime_p(30) or x.prediction > 10}
        twitters_w = twitters_w.sort_by {|x| [-(x.filenum||0), x.last_access_datetime]}
        group = {}
        group["未設定 総ファイル数↑(#{nday}d)"] = twitters_w
        group_list << group
      end

      if true
        nday = 360
        twitters_w = twitters
        twitters_w = twitters_w.select {|x| !x.last_access_datetime_p(-(nday))}
        twitters_w = twitters_w.select {|x| !x.last_access_datetime_p(60) or x.prediction > 10}
        twitters_w = twitters_w.sort_by {|x| [-(x.filenum||0), x.last_access_datetime]}
        group = {}
        group["未設定 総ファイル数↑(#{nday}d)"] = twitters_w
        group_list << group
      end

      if true
        nday = 0
        twitters_w = twitters
        #twitters_w = twitters_w.select {|x| !x.last_access_datetime_p(-(nday))}
        twitters_w = twitters_w.select {|x| !x.last_access_datetime_p(60) or x.prediction > 10}
        twitters_w = twitters_w.sort_by {|x| [-(x.filenum||0), x.last_access_datetime]}
        group = {}
        group["未設定 総ファイル数↑(#{nday}d)"] = twitters_w
        group_list << group
      end

      twitters_group = group_list[0].merge(*group_list)
      [twitters_group, twitters_total_count]
    end

    # 優先
    def index_high_priority(twitters, twt_params, prio)
      if twt_params.rating_gt > 0
        STDERR.puts %!#{twt_params.rating_gt}xyz!
        twitters = twitters.select {|x| x.rating == nil or x.rating >= twt_params.rating_gt }
      end
      twitters = twitters.select {|x| x.drawing_method == twt_params.param_target}

      if twt_params.ex_sp
        twitters = twitters.select {|x| !x.sp?}
      end

      if twt_params.hide_within_days > 0
        twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      else
        twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      end

      if twt_params.pred_cond_gt < 0
        twitters = twitters.select {|x| x.prediction < -(twt_params.pred_cond_gt)}
      else
        twitters = twitters.select {|x| x.prediction >= twt_params.pred_cond_gt}
      end

      twitters_check = index_chk(twitters)

      twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}

      ul_freq = twt_params.ul_freq
      if ul_freq == 0
      elsif ul_freq < 0
        twitters = twitters.select {|x| (x.update_frequency||0) <= -(ul_freq)}
      else
        twitters = twitters.select {|x| (x.update_frequency||0) >= (ul_freq)}
      end

      if twt_params.prm_filesize >= 0
        twitters = twitters.select {|x| (x.filesize||0) >= twt_params.prm_filesize}
      else
        twitters = twitters.select {|x| (x.filesize||0) <= -twt_params.prm_filesize}
      end

      prm_filenum = twt_params.prm_filenum
      if prm_filenum == 0
      elsif prm_filenum < 0
        twitters = twitters.select {|x| (x.filenum||0) <= -(prm_filenum)}
      else
        twitters = twitters.select {|x| (x.filenum||0) >= (prm_filenum)}
      end

      if twt_params.hide_within_days > 0
        twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      end
      
      if twt_params.disp_tab_target.presence
        STDERR.puts %!index_select()tab:#{twitters.size}\t'#{twt_params.disp_tab_target}'!
        twitters = twitters.select {|x| x.disp_tab_target == twt_params.disp_tab_target}
        STDERR.puts %!index_select()tab:#{twitters.size}!
      end
      
      STDERR.puts %!|zzz|#{twitters.size}|xxx!
      if prio
        if twt_params.rating_gt > 0
          n = twt_params.rating_gt
        else
          n = TMP_RATING
          n = nil
        end
        if n
          twitters_intvl = twitters.select {|x| x.interval_exceeded?(x.rating||0 >= n)}
        else
          twitters_intvl = twitters.select {|x| x.interval_exceeded?}
        end
      else
        twitters_intvl = twitters.select {|x| x.min_interval_exceeded?}
      end
      #STDERR.puts %!|zzz|#{twitters.size}|xxx!

      twitters_group = {}

      if twitters_intvl.size > 0
        #tmp_grp = twitters_intvl.group_by {|x| %!zzz#{Twitter::TWT_H_SEPARATOR}#{x.status}!}
        #twitters_group.merge!(tmp_grp)

        #t = twitters_intvl.first
        #STDERR.puts %!#{t.twtid}\t#{t.twtname}\t#{t.rating}!
        twitters_intvl = index_sort(twitters_intvl, twt_params)
        #t = twitters_intvl.first
        #STDERR.puts %!#{t.twtid}\t#{t.twtname}\t#{t.rating}!

        @twitters_total_count = twitters_intvl.count
        if twt_params.select_max > 0
          twitters_intvl = twitters_intvl.first(twt_params.select_max)
        end
        
        twitters_group = twt_group_by(twitters_intvl, twt_params.param_grp_sort_by, twt_params.param_grp_sort_spec)
      else
        STDERR.puts %!|zzz|ゼロ件!
      end

      if false
        if twitters_check.size > 0
          tmp_grp = twitters_check.group_by {|x| %!更新チェック#{Twitter::TWT_H_SEPARATOR}#{x.status}!}
          twitters_group.merge!(tmp_grp)
        end
      end

      twitters_group
    end

    def index_all_in_1(twitters, params, twt_params)
      
      filename = twt_params.filename
      STDERR.puts %!index_all_in_1:"#{filename}"(#{twitters.size})!
      if filename == "アクセス不可"
        grp = Tweet::get_unaccessible_twt_account_list
        ids = grp.keys
        twitters = twitters.select {|x| ids.include?(x.twtid) }
      end
      STDERR.puts %!index_all_in_1:"#{filename}"(#{twitters.size})!

      twitters = twitters.select {|x| x.rating == nil or x.rating >= twt_params.rating_gt }
      twitters = twitters.select {|x| x.drawing_method == params[:target]}

      ul_freq = twt_params.ul_freq#Util::get_param_num(params, :ul_freq)
      if ul_freq == 0
      elsif ul_freq < 0
        twitters = twitters.select {|x| (x.update_frequency||0) <= -(ul_freq)}
      else
        twitters = twitters.select {|x| (x.update_frequency||0) >= (ul_freq)}
      end

      prm_filenum = twt_params.prm_filenum#Util::get_param_num(params, :pfilenum)
      if prm_filenum == 0
      elsif prm_filenum < 0
        twitters = twitters.select {|x| (x.filenum||0) <= -(prm_filenum)}
      else
        twitters = twitters.select {|x| (x.filenum||0) >= (prm_filenum)}
      end

      if twt_params.hide_within_days > 0
        twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
      end
      
      if true
        twitters_wk = twitters

        if twt_params.pred_cond_gt > 0
          #twitters_wk = twitters_wk.select {|x| x.prediction >= twt_params.pred_cond_gt}
        end

        twitters_wk = twitters_wk.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
        twitters_wk = twitters_wk.select {|x| x.select_cond_aio(twt_params.pred_cond_gt)}

        #case twt_params.sort_by#params[:sort_by]
        #when SORT_BY::SORT_PRED_DESC
        #  twitters_wk = index_sort(twitters_wk, SORT_BY::RATING)
        #else
          twitters_wk = index_sort(twitters_wk, twt_params)
          STDERR.puts %!sort_by=#{params[:sort_by]}!
        #end

        twitters_group = twt_group_by(twitters_wk, params[:grp_sort_by], params[:grp_sort_spec])
      end

      if true
        twitters_check = index_chk(twitters)
        if twitters_check.size > 0
          tmp_grp = twitters_check.group_by {|x| %!更新チェック#{Twitter::TWT_H_SEPARATOR}#{x.status}!}
          twitters_group.merge!(tmp_grp)
        else
          STDERR.puts %!|xxx|更新なしゼロ件!
        end
      end

      twitters_group
    end

    def index_chk(twitters)
        twitters_check = twitters.select {|x| x.update_chk?}
        twitters_check = twitters_check.select {|x| x.select_cond_post_date}
        twitters_check = twitters_check.sort_by {|x| [-(x.rating||0), x.last_access_datetime, -x.prediction]}
        twitters_check
    end

    def index_unset(twitters, nday, hide_within_days)
      twitters_w = twitters
      if true
        twitters_w = twitters_w.select {|x| x.rating == nil or x.rating == 0}

        #twitters_w = twitters_w.select {|x| !x.last_access_datetime_p(-nday)}
        twitters_w = twitters_w.select {|x| !x.last_access_datetime_p(hide_within_days)}

        twitters_w = twitters_w.select {|x| Util::get_date_delta(x.created_at) <= nday}
        twitters_w = twitters_w.select {|x| x.status == nil}
        twitters_w = twitters_w.sort_by {|x| [-x.prediction, x.last_access_datetime]}

        group = {}
        group["未設定#{Twitter::TWT_H_SEPARATOR}最近登録(#{nday}d) 予測順"] = twitters_w

        #twitters_w = twitters_w.sort_by {|x| [-(x.filenum||0), x.last_access_datetime]}
        #group["未設定#{Twitter::TWT_H_SEPARATOR}最近登録(#{nday}d) ファイル数順+"] = twitters_w.select {|x| x.prediction >= 5}
        #group["未設定#{Twitter::TWT_H_SEPARATOR}最近登録(#{nday}d) ファイル数順"] = twitters_w
      end
      group
    end

    def index_all_in_one(twitters, params, rating_gt, rating_lt, target_hash)
      twitters = twitters.select {|x| x.rating == nil or x.rating >= rating_gt }
      if rating_lt > 0
        twitters = twitters.select {|x| x.rating == nil or x.rating < rating_lt }
      end
      twitters = twitters.select {|x| x.drawing_method == params[:target]}

      #### !!! こっちを先にやらないとだめ !!! ↓####
      #STDERR.puts %!twitters=#{twitters.size}!
      #twitters2 = twitters.select {|x| x.status == "長期更新なし" or x.status == "最近更新してない？"}
      
      #twitters_check = twitters.select {|x| x.status == "最近更新してない？"}
      twitters_check = twitters.select {|x| x.update_chk?}
      
      #STDERR.puts %!twitters2=#{twitters2.size}!
      ### ↑↑↑↑↑↑

      ####
      twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}

      twitters_group = {}

      if target_hash == nil or target_hash[GRP_SORT::GRP_SORT_ACCESS]
        twitters = twitters.sort_by {|x| [x.last_access_datetime, -(x.rating||0), -x.prediction]}
        twitters_group["#{rating_gt}:アクセス日順"] = twitters
      end

      if target_hash == nil or target_hash[GRP_SORT::GRP_SORT_PRED]
        twitters = twitters.sort_by {|x| [-x.prediction, -(x.rating||0), x.last_access_datetime]}

        if twt_params.hide_within_days > 0
          twitters = twitters.select {|x| !x.last_access_datetime_p(twt_params.hide_within_days)}
        end
        
        twitters_group["#{rating_gt}:予測順"] = twitters
      end

      twitters_total_count = twitters.size

      ### ###
      twitters = twitters.select {|x|x.select_cond_post_date()}

      if target_hash == nil or target_hash[GRP_SORT::GRP_SORT_UL]
        twitters = twitters.sort_by {|x| [(x.last_post_datetime || "2000-01-01"), -(x.rating||0), x.prediction]}
        twitters_group["#{rating_gt}:投稿日順"] = twitters
      end

      if target_hash == nil or target_hash[GRP_SORT::GRP_SORT_UL_ACCESS]
        twitters_tmp = twitters.select {|x| x.last_post_datetime}
        twitters_tmp = twitters_tmp.sort_by {|x| [-((x.last_access_datetime||"2000-01-01") - (x.last_post_datetime||"2000-01-01")), -(x.rating||0), x.prediction]}
        twitters_group["#{rating_gt}:#{GRP_SORT::GRP_SORT_UL_ACCESS}"] = twitters_tmp
      end

      if target_hash == nil or target_hash[GRP_SORT::GRP_SORT_NO_UPDATE]
        STDERR.puts %!|xxx|[#{rating_gt}](twitters_check.size)=#{twitters_check.size}!
        twitters_check = twitters_check.select {|x| x.select_cond_post_date}
        twitters_check = twitters_check.select {|x| x.status != Twitter::TWT_STATUS::STATUS_WAITING}
        twitters_check = twitters_check.sort_by {|x| [x.last_access_datetime, -(x.rating||0), -x.prediction]}
        if twitters_check.size > 0
          twitters_group["#{rating_gt}:更新なし"] = twitters_check
        else
          STDERR.puts %!|xxx|更新なしゼロ件/rating_gt=#{rating_gt}!
        end
      end

      if (target_hash == nil or target_hash[GRP_SORT::GRP_SORT_RATE]) and rating_gt != rating_lt
        twitters = twitters.select {|x| !x.last_access_datetime_p(5) or x.prediction > 5}

        #twitters = twitters.sort_by {|x| [-(x.rating||0), x.last_access_datetime, x.prediction]}
        twitters = twitters.sort_by {|x| [-(x.rating||0), -(x.prediction), x.last_access_datetime]}
        twitters_group["#{rating_gt}:評価順"] = twitters
      end

      [twitters_group, twitters_total_count]
    end

    def routine_group(twitters_arg, params, l_limit_r, u_limit_r)
      STDERR.puts %!#{l_limit_r}|#{u_limit_r}!
      if l_limit_r > u_limit_r
        raise "不正な引き数:#{l_limit_r}-#{u_limit_r}" 
      end

      twitters = twitters_arg
      group = {}

      twitters = twitters.select {|x| x.drawing_method == params[:target]}
      twitters = twitters.select {|x| x.status == Twitter::TWT_STATUS::STATUS_PATROL}
      
      twitters = twitters.sort_by {|x| [x.last_access_datetime, -(x.rating||0), -x.prediction]}

      twitters_pred_list = []
      twitters_accs_list = []

      rate = l_limit_r
      while rate <= u_limit_r
        #STDERR.puts %!#{rate} - #{u_limit_r}!
        twitters_wk = twitters.select {|x| x.rating == rate}
        rate += 1

        if twitters_wk.size == 0
          next
        end

        twitters_wk = twitters_wk.sort_by {|x| [-x.prediction, x.last_access_datetime]}
        twitters_pred_list << twitters_wk.first(1)[0]

        twitters_wk = twitters_wk.sort_by {|x| [x.last_access_datetime, -x.prediction]}
        twitters_accs_list << twitters_wk.first(1)[0]
      end

      if true
        group["(#{u_limit_r}-#{l_limit_r}):アクセス日順"] = twitters_accs_list.sort_by {|x| [-x.rating]}
        group["(#{u_limit_r}-#{l_limit_r}):予測数順"] = twitters_pred_list.sort_by {|x| [-x.rating]}
      end

      group
    end

    def index_sort(twitters, twt_params)
      case twt_params.sort_by
      when SORT_BY::SORT_ID
        twitters = twitters.sort_by {|x| [-x.id]}
      when SORT_BY::SORT_PRIORITY_DES
        twitters = twitters.sort_by {|x| x.sort_priority}
      when SORT_BY::SORT_POINT
        twitters = twitters.sort_by {|x| -x.point}
      when SORT_BY::SORT_PRED_ASC
        twitters = twitters.sort_by {|x| [x.prediction, x.last_access_datetime]}
      when SORT_BY::SORT_ACCESS_M_PRED_DESC
        #twitters = twitters.sort_by {|x| [-(x.last_access_day_num / 30), -x.prediction]}
        twitters = twitters.sort_by {|x| [-(x.last_access_day_num / 30), -x.prediction_h_ex]}
      when SORT_BY::SORT_ACCESS_Z_R
        #twitters = twitters.sort_by {|x| [-x.last_access_datetime_z, -(x.rating||0), -x.prediction]}
        twitters = twitters.sort_by {|x| [-x.last_access_datetime_z, -(x.rating||0), x.filenum||0, -x.prediction]}
      when SORT_BY::SORT_ACCESS_Z_R_PRED_A
        twitters = twitters.sort_by {|x| [-x.last_access_datetime_z, -(x.rating||0), x.prediction]}
      when SORT_BY::SORT_ACCESS_O2N
        twitters = twitters.sort_by {|x| [-x.last_access_datetime_days_elapsed, -(x.rating||0), -x.prediction]}
      when SORT_BY::SORT_ACCESS_N2O
        twitters = twitters.sort_by {|x| [-x.last_access_datetime.to_i]}
      when SORT_BY::M_R_ACCESS_W_PRED_A
        twitters = twitters.sort_by {|x| [-(x.last_access_day_num / 30), -x.rating_ex, -(x.last_access_day_num / 7), x.filenum||0, x.prediction]}
      when SORT_BY::R_ACCESS_W_PRED_A
        twitters = twitters.sort_by {|x| [-(x.rating||0), -(x.last_access_day_num / 7), x.prediction]}
      when SORT_BY::R_ACCESS_W_PRED_D
        twitters = twitters.sort_by {|x| [-(x.rating||0), -(x.last_access_day_num / 7), -x.prediction]}
      when SORT_BY::ACCESS_W
        twitters = twitters.sort_by {|x| [-(x.last_access_day_num / 7), -x.rating, -x.prediction]}
      when SORT_BY::ACCESS_W_PRED_A
        #twitters = twitters.sort_by {|x| [-(x.last_access_day_num / 7), -x.rating, x.prediction]}
        twitters = twitters.sort_by {|x| [-(x.last_access_day_num / 7), -x.rating_ex, x.prediction]}
      when SORT_BY::R_ACCESS
        twitters = twitters.sort_by {|x| [-(x.rating||0), -x.r18to_i, (x.last_access_datetime)]}
      when SORT_BY::FILENUM_DSC
        twitters = twitters.sort_by {|x| [-(x.filenum||0)]}
      when SORT_BY::FILENUM_ASC
        #twitters = twitters.sort_by {|x| [(x.filenum||0) / 25, -x.rating, -x.prediction]}
        twitters = twitters.sort_by {|x| x.sort_cond_spec("f:a:25, r, p")}
=begin arrayなのでorder使えない？よくわからん
        sort_conditions = {}
        sort_conditions[:filenum] = :asc
        sort_conditions[:rating] = :desc
        twitters = twitters.order(sort_conditions)
=end
      when SORT_BY::R_FILENUM_ASC
        twitters = twitters.sort_by {|x| [-x.rating, (x.filenum||0) / 25, -x.prediction]}
      when SORT_BY::SORT_PRED_DESC
        #twitters = twitters.sort_by {|x| [-x.prediction, x.last_access_datetime]}
        twitters = twitters.sort_by {|x| [-x.prediction_h_ex, x.last_access_datetime]}
      when SORT_BY::R_PRED_ASC
        twitters = twitters.sort_by {|x| [-(x.rating||0), x.prediction, x.last_access_datetime]}
      when SORT_BY::R_PRED_DESC
        twitters = twitters.sort_by {|x| [-(x.rating||0), -x.prediction, x.last_access_datetime]}
      when SORT_BY::SORT_CREATE
        twitters = twitters.sort_by {|x| x.created_at}
      when SORT_BY::SORT_REGISTERED_DESC
        twitters = twitters.sort_by {|x| x.created_at_day_num / 7}
      when SORT_BY::R_SORT_REGISTERED_DESC
        twitters = twitters.sort_by {|x| [-x.rating, x.created_at_day_num / 7]}
      when SORT_BY::SORT_FILESIZZE_DSC
        twitters = twitters.sort_by {|x| [-(x.filesize||0)]}
      when SORT_BY::SORT_POST_DATE_O2N
        twitters = twitters.sort_by {|x| [-(Util::get_date_delta(x.last_post_datetime) / 7), -x.prediction, (x.filenum||0) / 10]}
      when SORT_BY::RATING
        twitters = twitters.sort_by {|x| [-(x.rating||0), -x.prediction, x.last_access_datetime]}
      #when SORT_BY::TODO_CNT
      #when SORT_BY::TOTAL_CNT
      else
        twitters = twitters.sort_by {|x| [-(x.rating||0), -x.prediction, x.last_access_datetime]}
      end
      twitters
    end

    def twt_group_by(twitters, grp_sort_by, grp_sort_spec_arg)
      STDERR.puts %!"#{grp_sort_by}"/"#{grp_sort_spec_arg}"!
      grp_sort = 0
      case grp_sort_by
      when GRP_SORT::GRP_SORT_NONE
        twitters_group = {}
        twitters_group[""] = twitters
      when GRP_SORT::GRP_SORT_SPEC
        #twitters_group = twitters.group_by {|x| x.group_spec(grp_sort_spec_arg, twitters.size)}
        twitters_group = twitters.group_by {|x| x.group_spec(grp_sort_spec_arg)}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_AUTO
        #twitters_group = twitters.group_by {|x| x.a1o_auto_group_key}
        twitters_group = twitters.group_by {|x| x.a1o_auto_group_key(5, false, false)}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_ACCESS
        twitters_group = twitters.group_by {|x| %!#{x.last_access_datetime_days_elapsed / 30}ヶ月|評価#{x.rating}#{Twitter::TWT_H_SEPARATOR}#{Util::format_num(x.prediction, 10)}件!}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_ACCESS_W
        twitters_group = twitters.group_by {|x| x.group_key_test(grp_sort_by)}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_ACCESS_W_P
        twitters_group = twitters.group_by {|x| x.group_key_test(grp_sort_by)}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_R_P
        twitters_group = twitters.group_by {|x| x.group_key_test(grp_sort_by)}
      when GRP_SORT::GRP_SORT_R_A
        twitters_group = twitters.group_by {|x| x.group_key_test(grp_sort_by)}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_R_A_P
        twitters_group = twitters.group_by {|x| x.a1o_auto_group_key(3)}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_PRED
        twitters_group = twitters.group_by {|x| x.group_key_test(grp_sort_by)}
        grp_sort = 1
      when GRP_SORT::GRP_SORT_PRED_DESC
        twitters_group = twitters.group_by {|x| %!予測:#{Util::format_num(x.prediction, 10)}!}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_REGISTERED
        twitters_group = twitters.group_by {|x| %!#{Util::format_num(x.created_at_day_num / 30, 1)}!}
        grp_sort = 1
      when GRP_SORT::GRP_SORT_RATE
        twitters_group = twitters.group_by {|x| x.group_key_test(grp_sort_by)}
        grp_sort = -1
      when GRP_SORT::GRP_SORT_UL_FREQ
        if twitters.size < 100
          unit = 25
        else
          unit = 50
        end
        max = twitters.max {|a, b| (a.update_frequency||0) <=> (b.update_frequency||0)}
        if max
          digit = Math.log10(max.update_frequency).to_i + 1
        else
          digit = 1
        end

        twitters_group = twitters.group_by {|x| Util::format_num(x.update_frequency, unit, digit)}.sort_by {|k,v| k}.reverse.to_h
        STDERR.puts %!unit=#{unit}/digit=#{digit}!
      else
        twitters_group = twitters.group_by {|x| %!#{x.rating}|#{x.last_access_datetime_days_elapsed / 30}!}
        grp_sort = -1
      end

      if grp_sort > 0
        twitters_group = twitters_group.sort_by {|k, v| k}.to_h
      elsif grp_sort < 0
        twitters_group = twitters_group.sort_by {|k, v| k}.reverse.to_h
      else
      end

      twitters_group
    end
end


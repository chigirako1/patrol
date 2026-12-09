class HomeController < ApplicationController
  PRED_TWT = 8
  PRED_PXV = 5

  NUM_OF_DISP = 5

  def index
    rating_std = 80#85
    lat_no = 5
    @menus = [
      # =====================================
      # 
      # =====================================
      { :label => "pxv", :path => "" },
      #----------------------------------------
      { :label => "#pxv", :path => "" },
      { :label => "pxv",
        :path => artists_path
      },
      { :label => "pxv" + ArtistsController::MethodEnum::TWT_DB_UNREGISTERED_PXV_USER_ID,
        :path => artists_path(
          #page_title: "PXVテーブル未登録pxv user on TWT DB",
          file: ArtistsController::MethodEnum::TWT_DB_UNREGISTERED_PXV_USER_ID,
        )
      },
      { :label => "pxv AI 優先",
        :path => artists_path(
            #file: ArtistsController::MethodEnum::MODE_ALL_IN_1,
            #page_title: "",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,
            group_by: ArtistsController::GROUP_TYPE::GROUP_SPEC,
            group_spec: "{status}{r}||{am}ヶ月({aw}週)|{p10}",
            sort_by: ArtistsController::SORT_TYPE::SORT_RATING_O2N,#SORT_ACCESS_OLD_TO_NEW,
            #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS, #+ "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
            rating: 90,
            #step: 1,
            #num_of_times: 5,
            display_number: 11,
            last_access_datetime: 7,#3,
            thumbnail: false,
          )
      },
      { :label => "pxv AI アクセス日順",
        :path => artists_path(
            #file: ArtistsController::MethodEnum::MODE_ALL_IN_1,
            #page_title: "",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,
            group_by: ArtistsController::GROUP_TYPE::GROUP_SPEC,
            group_spec: "{status}{r}||{am}ヶ月({aw}週)",
            sort_by: ArtistsController::SORT_TYPE::SORT_ACCESS_OLD_TO_NEW,
            rating: 88,
            #step: 1,
            #num_of_times: 5,
            display_number: 11,
            last_access_datetime: 30,
            thumbnail: false,
          )
      },
      #----------------------------------------
      { :label => "#pxv未設定", :path => "" },
      { :label => "pxv 未設定 更新数[多]予測",
          :path => artists_path(
            page_title: "pxv 未設定 更新数[多]予測", 
            #sort_by: "id",
            sort_by: "予測▽",
            group_by: ArtistsController::GROUP_TYPE::GROUP_SPEC,
            group_spec: "{am}ヶ月({aw}週)||ファイル{f10}",
            #exclude_ai: "true",
            #status: "「長期更新なし」を除外",
            #point: 1, 
            prediction: 0, 
            #recent_filenum: 5,
            rating: 0, 
            #last_access_datetime: -100,#7,
            created_at: 60,
            display_number: 7,
            #year: 2023, 
            thumbnail: true
          )
      },
      { :label => "twt", :path => "" },
      #----------------------------------------
      { :label => "#twt", :path => "" },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先1",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 83,
          cond_or: true,
          hide_within_days: 4,
          pred: 16,
          select_max: 11,
          #num_of_disp: 3,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "【{r5}~】{az}|{px25}件::{rr}",
          sort_by: TwittersController::SORT_BY::SORT_PRIORITY_DES,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: "",
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}アクセス日順、評価ごと",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 88,
          #cond_or: true,
          hide_within_days: 30,
          #pred: 16,
          select_max: 150,
          num_of_disp: 3,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{rr}::{am}ヶ月",
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: "",
        ) 
      },
      { :label => "-", :path => "" },#------------------
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先(アクセス日順)",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 88,
          #pred: 44,
          hide_within_days: 11,
          select_max: 22,
          num_of_disp: 3,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          #grp_sort_spec: "{am}m|{p20}↑|{r}::{az}",
          grp_sort_spec: "{am}m|{rr}::{az}",
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_Z_R,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: "",
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先(アクセス日順)all",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 86,
          #cond_or: true,
          #pred: 33,
          hide_within_days: 60,
          #select_max: 22,
          num_of_disp: 3,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          #grp_sort_spec: "{am}m|{p20}↑|{r}::{az}",
          grp_sort_spec: "{am}ヶ月【{rr}】::{az}",
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_Z_R,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: "",
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先(評価・予測順)",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          target: Twitter::DRAWING_METHOD::DM_AI,
          #rating: 85,
          select_max: 22,
          num_of_disp: 2,
          cond_or: true,
          pred: 33,
          hide_within_days: 22,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{am}m【{r}】::{az}",
          sort_by: TwittersController::SORT_BY::R_PRED_DESC,
          ex_sp: true,
          thumbnail: "",
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先(評価・予測△順)",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          target: Twitter::DRAWING_METHOD::DM_AI,
          #rating: 85,
          select_max: 11,
          #num_of_disp: 2,
          #cond_or: true,
          #pred: 33,
          hide_within_days: 30,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{am}m【{r}】::{az}",
          sort_by: TwittersController::SORT_BY::R_ACCESS_W_PRED_A,
          ex_sp: true,
          thumbnail: "",
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先(評価・アクセス日順)",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          target: Twitter::DRAWING_METHOD::DM_AI,
          select_max: 11,
          num_of_disp: 10,
          hide_within_days: 14,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          #grp_sort_spec: "{am}ヶ月|{p20}件↑|【{r}】::{az}",
          grp_sort_spec: "{az}::【{r}】",
          sort_by: TwittersController::SORT_BY::R_ACCESS,
          ex_sp: true,
          thumbnail: "",
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先tmp",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 88,
          pred: -50,
          #hide_within_days: 5,
          select_max: 11,
          num_of_disp: 10,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{az}::評価{rr}",
          sort_by: TwittersController::SORT_BY::ACCESS_W_PRED_A,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: "",
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}予測△順(非表示日数指定)",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_HIGH_PRIORITY,
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 87,
          hide_within_days: 90,
          #cond_or: true,
          #select_max: 11,
          num_of_disp: 3,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "【{rr}】#{Twitter::TWT_H_SEPARATOR}{az}",
          sort_by: TwittersController::SORT_BY::SORT_PRED_ASC,
          ex_sp: true,
          thumbnail: ""
        ) 
      },
      { :label => "-", :path => "" },#------------------
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先|アクセス日順(非表示日数指定)88",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_SPEC_NON_DISP,
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 87,
          #pred: 11,
          hide_within_days: 30,
          #cond_or: true,
          select_max: 30,
          num_of_disp: 3,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          #grp_sort_spec: "{az}::評価{rr}",
          grp_sort_spec: "{rr}#{Twitter::TWT_H_SEPARATOR}{px15}",
          sort_by: TwittersController::SORT_BY::M_R_ACCESS_W_PRED_A,#R_ACCESS_W_PRED_D,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先|アクセス日順(非表示日数指定)85",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_SPEC_NON_DISP,
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 85,
          pred: 22,
          hide_within_days: 22,
          cond_or: true,
          select_max: 22,
          num_of_disp: 5,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{az}::評価{rr}",
          sort_by: TwittersController::SORT_BY::M_R_ACCESS_W_PRED_A,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先/予測順(非表示日数指定)",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_SPEC_NON_DISP,
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 85,
          pred: 22,
          #hide_within_days: 22,
          cond_or: true,
          select_max: 16,
          num_of_disp: 5,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{az}::評価{r}",
          sort_by: TwittersController::SORT_BY::SORT_PRED_DESC,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}優先/予測順(非表示日数指定)",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_SPEC_NON_DISP,
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 85,
          pred: 22,
          #hide_within_days: 22,
          cond_or: true,
          select_max: 16,
          num_of_disp: 5,
          #force_disp_day: 10,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{az}::評価{r}",
          sort_by: TwittersController::SORT_BY::SORT_PRED_DESC,
          ex_sp: true,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "-", :path => "" },#------------------
      { :label => "#{ApplicationHelper::DM_AI_ICON}ファイル数昇順△(少ない順)",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          status: Twitter::TWT_STATUS::STATUS_PATROL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::FILENUM_ASC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec:  "評価{rr1}～::{az}|予測{p10}～",
          rating: 85,
          cond_or: true,
          hide_within_days: 22,
          pred: 33,
          pfilenum: -1500,
          select_max: 11,
          #num_of_disp: 3,
          ex_sp: true,
          #created_at: 180,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}ファイル数△昇順",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          status: Twitter::TWT_STATUS::STATUS_PATROL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::FILENUM_ASC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          #grp_sort_spec: "{p50}件～|評価{r1}|{m}ヶ月({w}週)～::{p10}件～",
          grp_sort_spec: "評価{r1}|{m}ヶ月({w}週)～::{p10}件～",
          rating: 80,
          pfilenum: -500,
          cond_or: true,
          pred: 22,
          hide_within_days: 15,
          select_max: 11,
          #num_of_disp: 3,
          ex_sp: true,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}評価/ファイル数昇順△(1ヶ月空き)",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          status: Twitter::TWT_STATUS::STATUS_PATROL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::R_FILENUM_ASC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{rr}|{m}ヶ月({w}週)～::{p10}件～",
          pfilenum: -500,
          rating: 80,
          cond_or: true,
          hide_within_days: 30,
          pred: 33,
          select_max: 11,
          #num_of_disp: 3,
          ex_sp: true,
          thumbnail: ""
        )
      },
      { :label => "-", :path => "" },#------------------
      { :label => "#{ApplicationHelper::DM_AI_ICON}評価/登録日順",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::R_SORT_REGISTERED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec:  "{am}|{rr}::{az}|{p15}",
          rating: 85,
          hide_within_days: 14,
          #pfilenum: -1500,
          select_max: 22,
          #num_of_disp: 3,
          ex_sp: true,
          pred: 15,
          created_at: 90,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}評価/予測数▽順(新)",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::R_PRED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          #grp_sort_spec: "{qq450}評価{r}::予測{p10}～|{m}ヶ月({w}週)～",
          grp_sort_spec: "評価{r}::予測{p10}～|{m}ヶ月({w}週)～",
          created_at: 60,
          rating: 84,
          cond_or: true,
          hide_within_days: 14,
          pred: 22,
          select_max: 11,
          #num_of_disp: 3,
          #ul_freq: -500,
          ex_sp: true,
          thumbnail: ""
        )
      },
      { :label => "-", :path => "" },#------------------
      { :label => "#{ApplicationHelper::DM_AI_ICON}評価/予測順(予測数制限)",
        :path => twitters_path(
          #page_title: "all",
          status: Twitter::TWT_STATUS::STATUS_PATROL,
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::R_PRED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{qq450}評価{r1}::予測{p10}～|{m}ヶ月({w}週)～", #"{qq450}評価{r1}|{m}ヶ月({w}週)～::{p10}",
          rating: 86,
          hide_within_days: 3,
          select_max: 11,
          #num_of_disp: 3,
          #ul_freq: -500,
          ex_sp: true,
          pred: 33,#18,
          thumbnail: ""
        )
      },
      { :label => "-", :path => "" },#------------------
      { :label => "#{ApplicationHelper::DM_AI_ICON}更新頻度高すぎ",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::R_ACCESS,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "評価{r1}|{m}ヶ月({w}週)～::{p10}件～# {p25}",
          rating: 85,
          hide_within_days: 3,
          select_max: 11,
          ul_freq: 500,
          #num_of_disp: 3,
          ex_sp: true,
          pred: 33,
          thumbnail: ""
        )
      },
      { :label => "-", :path => "" },#------------------
      { :label => "#{ApplicationHelper::DM_AI_ICON}予測順",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_PRED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{qq450}評価{r1}::予測{p10}～|{m}ヶ月({w}週)～", #"{qq450}評価{r1}|{m}ヶ月({w}週)～::{p10}",
          rating: 85,
          hide_within_days: 14,
          select_max: 11,
          #num_of_disp: 3,
          #ul_freq: -500,
          ex_sp: true,
          pred: 33,#18,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}評価/予測数順(1週間空き)",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::R_PRED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "評価{r1}|{m}ヶ月({w}週)～::{p10}件～# {p25}",
          rating: 85,
          hide_within_days: 7,
          pred: 22,
          select_max: 11,
          #num_of_disp: 3,
          ex_sp: true,
          thumbnail: ""
        )
      },
      { :label => "-", :path => "" },#------------------
      { :label => "#{ApplicationHelper::DM_AI_ICON}アクセス週順",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::ACCESS_W,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "評価{r1}::{aw}週|{p40}～件",
          rating: 86,
          hide_within_days: 7,
          select_max: 30,
          num_of_disp: 3,
          ex_sp: true,
          #pred: 0,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}アクセス週順(OR)",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::ACCESS_W,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{aw4}週|{p30}～件::{aw}週|評価{r1}",
          rating: 88,
          cond_or: true,
          pred: 33,
          hide_within_days: 33,
          select_max: 22,
          num_of_disp: 3,
          ex_sp: true,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}アクセス日順",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "評価{r1}::{p30}",
          rating: 86,
          hide_within_days: 7,
          #select_max: 50,
          num_of_disp: 3,
          ex_sp: true,
          #pred: 0,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}アクセス日順(YMD)",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_Z_R,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "評価{r1}::{p30}",
          rating: 83,
          cond_or: true,
          hide_within_days: 33,
          pred: 33,
          select_max: 11,
          #num_of_disp: 3,
          ex_sp: true,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}最近アクセス",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "評価{r1}::{p30}",
          rating: 87,
          hide_within_days: -14,
          select_max: 11,
          #num_of_disp: 3,
          ex_sp: true,
          pred: 22,
          thumbnail: ""
        )
      },
      { :label => "#{ApplicationHelper::DM_AI_ICON}評価/アクセス日順(1ヶ月空き)",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::R_ACCESS_W_PRED_A,#R_ACCESS,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,#GRP_SORT_RATE,#,
          grp_sort_spec: "評価{r1}|{m}ヶ月({w}週)～::{p10}件～# {p25}",
          rating: 80,
          hide_within_days: 30,
          #pred: 0,
          select_max: 11,
          #num_of_disp: 3,
          ex_sp: true,
          thumbnail: ""
        )
      },
      #----------------------------------------
      { :label => "-", :path => "" },
      { :label => "twt AI 最近アクセス分",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_REGISTERED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{f_100}::予測{p10}～|評価{r1}# {cyymm}",#"{ad2}日～|{cyymm}::予測{p10}～|評価{r1}", #"{ad}日|{cyymm}|予測{p10}～::評価{r1}", #"{cyymm}|予測{p10}～::評価{r1}",#予測{p10}～|{r5}～::{cm}|評価{r1},
          rating: 87,
          hide_within_days: -21,
          num_of_disp: 3,
          ex_sp: true,
          pred: 22,
          created_at: 180,
          thumbnail: ""
        )
      },
      { :label => "twt AI アクセス日時順（新→旧）",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          #target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_N2O,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_NONE,
          #rating: 87,
          hide_within_days: -7,
          select_max: 11,
          #num_of_disp: 3,
          #ex_sp: true,
          #pred: 22,
          #created_at: 180,
          thumbnail: ""
        )
      },
      { :label => "twt AI アクセス日順",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{m}ヶ月({ad15}日)～|評価{r3}～|予測{p45}～(45)|{w}週::予測{p15}～|評価{r1}",
          rating: 86,
          hide_within_days: 7,
          select_max: 50,
          num_of_disp: 3,
          ex_sp: true,
          #pred: 0,
          thumbnail: ""
        )
      },
      { :label => "twt AI xxx",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          filename: TwittersController::FileEnum::FILE_TWEET, #"<tweet>",
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{m}ヶ月({ad15}日)～|評価{r3}～|予測{p45}～(45)|{w}週::予測{p15}～|評価{r1}", #"{m}ヶ月～|予測{p45}～(45)|{w}週|予測{p15}～::評価{r1}", #"{m}ヶ月～|予測{p45}～|{{w}週|予測{p15}～::評価{r1}",
          rating: 86,
          hide_within_days: 7,
          select_max: 50,
          num_of_disp: 3,
          ex_sp: true,
          #pred: 0,
          thumbnail: ""
        )
      },
=begin
      { :label => "twt AI [85]アクセス日順(1M)",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "評価{r1}|{restrict}|{m}ヶ月({w}週)～::{p20}",
          rating: 85,
          hide_within_days: 30,
          select_max: 30,
          #num_of_disp: 3,
          ex_sp: true,
          #pred: 0,
          thumbnail: ""
        )
      },
=end
      { :label => "twt AI point",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          status: Twitter::TWT_STATUS::STATUS_PATROL,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_POINT,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,#GRP_SORT_NONE,
          grp_sort_spec: "{az}::{r}",
          ex_sp: true,
          rating: 80,
          cond_or: true,
          hide_within_days: 7,
          pred: 11,
          select_max: 11,
          #num_of_disp: 3,
          thumbnail: ""
        )
      },
      { :label => "-", :path => "" },
      { :label => "#twt URLファイル", :path => "" },
      { :label => " twt(i)最近★",
          :path => artists_twt_index_path(
            filename: "latest 15",
            #hide_day: 30,
            #show_times: 2,
            #url_cnt: 2,
            #grp_sort_spec: "{az}#{Twitter::TWT_H_SEPARATOR}{r}",
            grp_sort_spec: TwittersController::GRP_SPC_T_DM + "{r}|{az}|{p25}#{Twitter::TWT_H_SEPARATOR}{r}",
            target: ArtistsController::FileTarget::FT_TWT_I,
          )
      },
      { :label => " twt(i)今月",
          :path => artists_twt_index_path(
            filename: "thismonth",
            #hide_day: 30,
            #show_times: 2,
            #url_cnt: 2,
            grp_sort_spec: TwittersController::GRP_SPC_T_DM + "{az}|{r}#{Twitter::TWT_H_SEPARATOR}{p50}件",
            target: ArtistsController::FileTarget::FT_TWT_I,
          )
      },
      { :label => " twt(i)先月",
          :path => artists_twt_index_path(
            filename: "lastmonth",
            grp_sort_spec: TwittersController::GRP_SPC_T_DM + "{az}|{p50}件#{Twitter::TWT_H_SEPARATOR}{r}",
            target: ArtistsController::FileTarget::FT_TWT_I,
          )
      },
      { :label => " twt(i) 2606",
          :path => artists_twt_index_path(
            filename: "target2606",
            #grp_sort_spec: TwittersController::GRP_SPC_T_DM + "{az}|{p50}件#{Twitter::TWT_H_SEPARATOR}{r}",
            grp_sort_spec: TwittersController::GRP_SPC_T_DM + "{r5}~|{az}#{Twitter::TWT_H_SEPARATOR}【{rr}】",
            target: ArtistsController::FileTarget::FT_TWT_I,
          )
      },
      { :label => " twt(i) 2608",
          :path => artists_twt_index_path(
            filename: "target2608",
            #grp_sort_spec: TwittersController::GRP_SPC_T_DM + "{az}|{p50}件#{Twitter::TWT_H_SEPARATOR}{r}",
            grp_sort_spec: TwittersController::GRP_SPC_T_DM + "{r5}~|{az}#{Twitter::TWT_H_SEPARATOR}【{rr}】",
            target: ArtistsController::FileTarget::FT_TWT_I,
          )
      },
      { :label => " twt(i)今月+3",
          :path => artists_twt_index_path(
            filename: "thismonth 3",
            grp_sort_spec: TwittersController::GRP_SPC_T_DM + TwittersController::GRP_SPC_T_RR_S_AZ,
            target: ArtistsController::FileTarget::FT_TWT_I,
          )
      },
      { :label => " twt(i) all",
          :path => artists_twt_index_path(
            target: ArtistsController::FileTarget::FT_TWT_I,
            filename: "all",
            grp_sort_spec: TwittersController::GRP_SPC_T_DM + "{az}|{p50}件#{Twitter::TWT_H_SEPARATOR}{r}",
            #hide_day: 30,
            #show_times: 2,
            #url_cnt: 2,
          )
      },
      { :label => "-", :path => "" },
      { :label => "Tweet url list summary(ai) 今年",
        :path => tweets_path(
          #page_title: "Tweets",
          mode: TweetsController::ModeEnum::URL_LIST_SUMMARY,
          sort_by: TwittersController::SORT_BY::TODO_CNT,#SORT_PRED_DESC,
          #filename: "thismonth",
          filename: "thisyear 1",
          #hide_within_days: 15,
          #created_at: 30,
          pred: 30,
          rating: rating_std,
          todo_cnt: 1,#1,
          target: Twitter::DRAWING_METHOD::DM_AI,
        )
      },
      { :label => "#twt状況チェック", :path => "" },
      { :label => "twt 状況チェック",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_ALL,
          sort_by: TwittersController::SORT_BY::R_ACCESS,
          status: Twitter::TWT_STATUS::STATUS_CHECK,
          target: Twitter::DRAWING_METHOD::DM_AI,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{unset}{r}",
          #no_pxv: true,
          #rating: 0,
          #pfilesize: Twt::FILESIZE_THRESHOLD_KB,
          #hide_within_days: 1,
          #created_at: 45,
          select_max: 11,
          #num_of_disp: 3, #NUM_OF_DISP,
          #pred: 0,
          #thumbnail: "t"
        )
      },
      { :label => "twt 状況チェック:#{Twitter::TWT_STATUS::STATUS_NO_UPDATE_IM}",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_ALL,
          sort_by: TwittersController::SORT_BY::R_ACCESS,
          status: Twitter::TWT_STATUS::STATUS_NO_UPDATE_IM,
          target: Twitter::DRAWING_METHOD::DM_AI,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{unset}{r}",
          select_max: 11,
          hide_within_days: 15,
        )
      },
      { :label => "twt 状況チェック:#{Twitter::TWT_STATUS::STATUS_WAITING}",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_ALL,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          status: Twitter::TWT_STATUS::STATUS_WAITING,
          target: Twitter::DRAWING_METHOD::DM_AI,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{unset}{r}",
          select_max: 11,
          #hide_within_days: 15,
        )
      },
      { :label => "#twt未設定", :path => "" },
      { :label => "twt 未設定 ファイルサイズ大",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_ALL,
          sort_by: TwittersController::SORT_BY::SORT_PRED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{unset}{am}月::予測{p5}～|{unset}{aw}週～",
          #no_pxv: true,
          rating: 0,
          pfilesize: Twt::FILESIZE_THRESHOLD_KB,
          ul_freq: Twt::UL_FREQUECNTY_THRESHOLD,
          #hide_within_days: 1,
          created_at: 90,
          select_max: 11,
          #num_of_disp: 3, #NUM_OF_DISP,
          #pred: 0,
          target: "",
          thumbnail: "t"
        )
      },
      { :label => "-", :path => "" },
      { :label => "twt 未設定 アクセス月/予測数順",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_ALL,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_M_PRED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{unset}{az}::予測{p5}～",
          #no_pxv: true,
          rating: 0,
          hide_within_days: 1,
          created_at: 90,
          select_max: 9,
          #num_of_disp: 3, #NUM_OF_DISP,
          #pred: 0,
          target: "",
          thumbnail: "t"
        )
      },
      { :label => "twt 未設定 投稿日順",
        :path => twitters_path(
          #page_title: "未設定 id",
          mode: TwittersController::ModeEnum::MODE_ALL,
          sort_by: TwittersController::SORT_BY::SORT_POST_DATE_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{unset}{pw}週～::予測{p5}～",
          #no_pxv: true,
          rating: 0,
          hide_within_days: 1,
          created_at: 90,
          select_max: 9,
          #num_of_disp: 3, #NUM_OF_DISP,
          #pred: 0,
          target: "",
          thumbnail: "t"
        )
      },
      { :label => "twt 未設定 ファイル数△昇順",
        :path => twitters_path(
          mode: TwittersController::ModeEnum::MODE_ALL,
          status: Twitter::TWT_STATUS::STATUS_UNSET,
          #sort_by: TwittersController::SORT_BY::FILENUM_ASC,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "({pw}週)～|{p5}件～",
          rating: 0,
          pfilenum: -6,
          hide_within_days: 1,
          created_at: 90,
          #num_of_disp: NUM_OF_DISP,
          select_max: 9,
          target: "",
          thumbnail: "t"
        )
      },
      { :label => "-", :path => "" },
      { :label => "twt 未設定 アクセス日順",
        :path => twitters_path(
          #page_title: "未設定 id",
          mode: TwittersController::ModeEnum::MODE_ALL,#"id",
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          #grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_PRED_DESC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{unset}{w}週～::{p10}件～",
          #no_pxv: true,
          rating: 0,
          #cond_or: true,
          hide_within_days: 22,
          #pred: 0,
          created_at: 90,
          num_of_disp: NUM_OF_DISP,
          select_max: 9,
          target: "",
          thumbnail: "t"
        )
      },
      { :label => "twt 未設定 ファイル数順",
        :path => twitters_path(
          #page_title: "未設定 id",
          mode: TwittersController::ModeEnum::MODE_ALL,#"id",
          sort_by: TwittersController::SORT_BY::FILENUM_ASC,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "({w}週)～|{p5}件～",
          #no_pxv: true,
          rating: 0,
          cond_or: true,
          hide_within_days: 11,
          pred: 11,
          created_at: 90,
          num_of_disp: NUM_OF_DISP,
          select_max: 9,
          target: "",
          thumbnail: "t"
        )
      },
      # =====================================
      # =====================================
      { :label => "#twtその他", :path => "" },
      { :label => "twt(dir-archive fsチェック)", :path => artists_twt_index_path(dir: ArtistsController::DIR_TYPE::ARCHIVE_CHECK) },
      { :label => "-", :path => "" },
      { :label => "twt(dir-tweet)", :path => artists_twt_index_path(dir: ArtistsController::DIR_TYPE::DIR_TWEET) },
      { :label => "-", :path => "" },
      { :label => "twt AI vid_chk",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          filename: TwittersController::FileEnum::FILE_VID_CHK,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{rr}",
          rating: 55,
          #hide_within_days: 7,
          #select_max: 50,
          #num_of_disp: 3,
          #ex_sp: true,
          #pred: 0,
          thumbnail: ""
        )
      },

      # =====================================
      # 
      # =====================================
      # =====================================
      { :label => "twt動画🎞️", :path => "" },
      # ----------------------------
      { :label => "#twt動画🎞️", :path => "" },
      { :label => "twt(動画🎞️URLリスト)", :path => artists_twt_index_path(dir: ArtistsController::DIR_TYPE::DT_MOV_URL) },
      { :label => "twt(dir-sp📲 動画🎞️fsチェック)", :path => artists_twt_index_path(dir: ArtistsController::DIR_TYPE::SP_VID) },
      # =====================================
      # 
      # =====================================
      # =====================================
      { :label => "DB更新", :path => "" },
      # ----------------------------
      { :label => "#twt", :path => "" },
      { :label => "twt(dir-DB更新 BY FS)", :path => artists_twt_index_path(dir: ArtistsController::DIR_TYPE::DT_UPDATE) },
      { :label => "tweets(dir-DB更新 BY FS)", :path => tweets_update_recods_index_path() },
      { :label => "-", :path => "" },
      { :label => "twt(ファイルサイズ登録)", :path => artists_twt_index_path(dir: ArtistsController::DIR_TYPE::REG_FILESIZE) },

      { :label => "#pxv", :path => "" },
      { :label => "pxv (dir-DB更新 BY FS)",
          :path => artists_path(
            page_title: "pxv (dir-DB更新 BY FS)", 
            file: ArtistsController::MethodEnum::TABLE_UPDATE_NEW_USER,
            display_number: 11
          )
      },

      # =====================================
      # ----------------------------
      { :label => "sp", :path => "" },
      { :label => "twt(dir-sp📲 ディレクトリ一覧表示)", :path => artists_twt_index_path(dir: ArtistsController::DIR_TYPE::SMARTPHONE) },
      { :label => "twt AI sp_chk",
        :path => twitters_path(
          #page_title: "all",
          mode: TwittersController::ModeEnum::MODE_ALL,
          filename: TwittersController::FileEnum::FILE_SP_CHK,
          target: Twitter::DRAWING_METHOD::DM_AI,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{r}",
          rating: 1,
          #hide_within_days: 7,
          select_max: 50,
          #num_of_disp: 3,
          #ex_sp: true,
          #pred: 0,
          thumbnail: ""
        )
      },
      { :label => "-", :path => "" },
      { :label => "Artist::stats 📲 sp",   :path => artists_stats_index_path(target: "sp") },
      # ----------------------------
      { :label => "stats", :path => "" },
      { :label => "-", :path => "" },
      { :label => "Artist::stats",   :path => artists_stats_index_path(target: "") },
      { :label => "Artist::stats 📲 動画🎞️", :path => artists_stats_index_path(target: "video") },
      # ----------------------------
      { :label => "url file", :path => "" },
      { :label => "最新ファイル 全(優先度順)",
          :path => artists_twt_index_path(
            filename: "latest",
            #hide_day: 90,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{p30}|{r}#{Twitter::TWT_H_SEPARATOR}{az}|{p15}",
            #grp_sort_spec: "{interval7}{残url_cnt件}|【{r}】|{aw2}週~#{Twitter::TWT_H_SEPARATOR}{az}|{p15}件~",
            grp_sort_spec: "{interval7}{[残url_cnt件]}【{r}】#{Twitter::TWT_H_SEPARATOR}{aw}週~",
          )
      },
      { :label => "最新ファイル 全(url tweet id順)",
          :path => artists_twt_index_path(
            filename: "latest",
            hide_day: 5,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{残url_cnt件}|{tweet_dt週前}|{az}|{p50}件#{Twitter::TWT_H_SEPARATOR}【{r}】",
            grp_sort_spec: "{interval7}U:{tweet_dt週前}({残url_cnt件})|A:{az}#{Twitter::TWT_H_SEPARATOR}【{r}】{p50}件",
          )
      },
      { :label => "最新ファイル 全(アクセス日順)",
          :path => artists_twt_index_path(
            filename: "latest",
            #hide_day: 90,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{interval7}{az}|{p15}件~#{Twitter::TWT_H_SEPARATOR}【{r}】",
            #grp_sort_spec: "{interval7}{az}#{Twitter::TWT_H_SEPARATOR}【{r}】|{p15}件~",
            grp_sort_spec: "{interval7}{[残url_cnt件]|}【{r4}~】|{az}#{Twitter::TWT_H_SEPARATOR}{p15}~",
          )
      },
      { :label => "最新ファイル 全(予測数順)",
          :path => artists_twt_index_path(
            filename: "latest",
            #hide_day: 90,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{interval7}{[残url_cnt件]}{p25}↑|{az}#{Twitter::TWT_H_SEPARATOR}{r}",
            grp_sort_spec: "{interval7}{[残url_cnt件]}【{r4}~】|{px15}↑#{Twitter::TWT_H_SEPARATOR}{az}",
          )
      },
      { :label => "最新ファイル 全(xx順)",
          :path => artists_twt_index_path(
            filename: "latest",
            #hide_day: 90,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{p30}|{r}#{Twitter::TWT_H_SEPARATOR}{az}|{p15}",
            grp_sort_spec: "{interval7}[{残url_cnt0件~}]{p15}件~#{Twitter::TWT_H_SEPARATOR}{az}",
          )
      },
      { :label => "-", :path => "" },
      { :label => "最新ファイル+4 全(予測数順)",
          :path => artists_twt_index_path(
            filename: "latest 4",
            #hide_day: 90,
            rating: rating_std,
            #show_times: 2,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: TwittersController::GRP_SPC_T_U_R_PX_AZ,
          )
      },
      { :label => "最新ファイル+4 全(アクセス日順)",
          :path => artists_twt_index_path(
            filename: "latest 4",
            #hide_day: 90,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{interval7}[{残url_cnt0件~}]{az}|{px25}件~#{Twitter::TWT_H_SEPARATOR}{r}",
            grp_sort_spec: "{interval7}[{残url_cnt0件~}]【{r5}~】{az}#{Twitter::TWT_H_SEPARATOR}{r}",
          )
      },
      { :label => "最新ファイル+4 全(優先度順)",
          :path => artists_twt_index_path(
            filename: "latest 4",
            #hide_day: 90,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{interval7}{r5}↑|{az}|{p25}件#{Twitter::TWT_H_SEPARATOR}【{r}】{p15}件~",
            #grp_sort_spec: "{interval7}{am}ヶ月|【{r}↑】|{az}#{Twitter::TWT_H_SEPARATOR}{p25}件~",
            grp_sort_spec: "{interval7}[{残url_cnt件}]{am}ヶ月#{Twitter::TWT_H_SEPARATOR}【{r}↑】",
          )
      },
      { :label => "-", :path => "" },
      { :label => "26/08 tweet日順",
          :path => artists_twt_index_path(
            filename: "target2608",
            rating: rating_std,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: "[{残url_cnt件}]{p50}件~|{tweet_dt週前}#{Twitter::TWT_H_SEPARATOR}【{r}】|{az}",
          )
      },
      { :label => "26/09 tweet日順",
          :path => artists_twt_index_path(
            filename: "target2609",
            rating: rating_std,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: "[{残url_cnt件}]{p50}件~|{tweet_dt週前}#{Twitter::TWT_H_SEPARATOR}【{r}】|{az}",
          )
      },
      { :label => "26/09 優先度順",
          :path => artists_twt_index_path(
            filename: "target2609",
            rating: rating_std,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: "{[残url_cnt0件]}【{r}】#{Twitter::TWT_H_SEPARATOR}{p25}~",
          )
      },
      { :label => "-", :path => "" },
      { :label => "今月ファイル+1 優先度・アクセス日順",
          :path => artists_twt_index_path(
            filename: "thismonth 1",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: "{interval7}{[残url_cnt0件]}【{r4}~】#{Twitter::TWT_H_SEPARATOR}{az}",
          )
      },
      { :label => "今月ファイル+1 予測数順",
          :path => artists_twt_index_path(
            filename: "thismonth 1",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{interval7}{[残url_cnt0件]}{px25}~|{az}#{Twitter::TWT_H_SEPARATOR}【{r4}~】",
            grp_sort_spec: "{interval7}{[残url_cnt0件]}{px25}~#{Twitter::TWT_H_SEPARATOR}【{r}~】",
          )
      },
      { :label => "今月ファイル+1 優先度・予測数順",
          :path => artists_twt_index_path(
            filename: "thismonth 1",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: "{interval7}{[残url_cnt0件]}【{r4}~】#{Twitter::TWT_H_SEPARATOR}{px15}~|{az}",
          )
      },
      { :label => "今月ファイル+1 アクセス日順",
          :path => artists_twt_index_path(
            filename: "thismonth 1",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: "{interval7}{[残url_cnt0件]}{az}|{px25}~#{Twitter::TWT_H_SEPARATOR}【{r4}~】",
          )
      },
      { :label => "今月ファイル+1 優先度順",
          :path => artists_twt_index_path(
            filename: "thismonth 1",
            rating: rating_std,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            show_times: 1,
            #grp_sort_spec: "{interval7}{残url_cnt0件|}【{r}】#{Twitter::TWT_H_SEPARATOR}{az}|{p25}件~",
            #grp_sort_spec: "{interval7}{[残url_cnt0件~]|}{am}ヶ月|【{r2}~】#{Twitter::TWT_H_SEPARATOR}{aw2}週~|{p15}件~",
            grp_sort_spec: "{interval7}{[残url_cnt件]}|{am}ヶ月【{r}】#{Twitter::TWT_H_SEPARATOR}{px15}件~",
          )
      },
      { :label => "今月ファイル+1 登録日ごと",
          :path => artists_twt_index_path(
            filename: "thismonth 1",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: "{cyymm7}|{p50}#{Twitter::TWT_H_SEPARATOR}{r}{qq}",
          )
      },
      { :label => "-", :path => "" },
      { :label => "今月ファイル+5 twt【未登録】",
          :path => artists_twt_index_path(
            filename: "thismonth 5",
            #hide_day: 30,
            #rating: rating_std,
            #show_times: 2,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_UNKNOWN_ONLY,
          )
      },
      { :label => "-", :path => "" },
      { :label => "今月ファイル(tweet日順)",
          :path => artists_twt_index_path(
            filename: "thismonth",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{[残url_cnt件]}{ファイルtweet_dt週前}#{Twitter::TWT_H_SEPARATOR}【{r5}~】",
            grp_sort_spec: "{[残url_cnt件]}【{r3}~】{ファイル:tweet_dt週前}#{Twitter::TWT_H_SEPARATOR}{px15}~",
          )
      },
      { :label => "今月ファイル(予測数順)",
          :path => artists_twt_index_path(
            filename: "thismonth",
            rating: rating_std,
            show_times: 1,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            #grp_sort_spec: "{interval7}{[残url_cnt件]|}【{r5}~】|{p15}件~|{az}#{Twitter::TWT_H_SEPARATOR}【{r}】",
            grp_sort_spec: TwittersController::GRP_SPC_T_U_R_PX_AZ,
          )
      },
      { :label => "今月ファイル(アクセス日順)",
          :path => artists_twt_index_path(
            filename: "thismonth",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: TwittersController::GRP_SPC_T_U_R_AZ_S_R,
          )
      },
      { :label => "-", :path => "" },
      { :label => "先月ファイル (予測数)",
          :path => artists_twt_index_path(
            filename: "lastmonth",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: TwittersController::GRP_SPC_T_U_R_PX_R,
          )
      },
      { :label => "先月ファイル (アクセス日)",
          :path => artists_twt_index_path(
            filename: "lastmonth",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: TwittersController::GRP_SPC_T_U_R_AZ_S_R,
          )
      },
      { :label => "先月ファイル (優先度)",
          :path => artists_twt_index_path(
            filename: "lastmonth",
            #hide_day: 30,
            rating: rating_std,
            show_times: 1,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: TwittersController::GRP_SPC_T_URL_RA_PX,
          )
      },
      { :label => "-", :path => "" },
      { :label => "今年ファイル all",
          :path => artists_twt_index_path(
            filename: "thisyear",
            hide_day: 30,
            rating: rating_std,
            #show_times: 2,
            pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            grp_sort_spec: "{interval7}残{url_cnt}件|{az}|【{r}】#{Twitter::TWT_H_SEPARATOR}{p25}",
          )
      },
      { :label => "今年ファイル all #{Twitter::DRAWING_METHOD::DM_HAND}",
          :path => artists_twt_index_path(
            filename: "thisyear",
            hide_day: 30,
            rating: rating_std,
            #show_times: 2,
            pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            dm: Twitter::DRAWING_METHOD::DM_HAND,
            grp_sort_spec: "{interval7}[{残url_cnt件}]{az}|【{r}】#{Twitter::TWT_H_SEPARATOR}{p25}",
          )
      },
      { :label => "今年ファイル all #{Twitter::DRAWING_METHOD::DM_REPRINT}",
          :path => artists_twt_index_path(
            filename: "thisyear",
            hide_day: 30,
            rating: rating_std,
            #show_times: 2,
            pred: 5,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
            dm: Twitter::DRAWING_METHOD::DM_REPRINT,
            grp_sort_spec: "{interval7}[{残url_cnt件}]{az}|【{r}】#{Twitter::TWT_H_SEPARATOR}{p25}",
          )
      },
      { :label => "今年ファイル twt未登録",
          :path => artists_twt_index_path(
            filename: "thisyear 1",
            #hide_day: 30,
            #rating: rating_std,
            #show_times: 2,
            #pred: 5,
            target: ArtistsController::FileTarget::TWT_UNKNOWN_ONLY,
          )
      },
      { :label => "今年ファイル pxv未登録",
          :path => artists_twt_index_path(
            filename: "thisyear 1",
            #hide_day: 30,
            rating: rating_std,
            #show_times: 2,
            #pred: 5,
            target: ArtistsController::FileTarget::PXV_UNKNOWN_ONLY,
          )
      },
      { :label => "-", :path => "" },
      { :label => "最新ファイル twt未知",
          :path => artists_twt_index_path(
            filename: "latest",
            hide_day: 30,
            #force_disp_day: 90,
            #pred: 5,
            target:"twt,twt未知",
          )
      },
      { :label => "最新ファイル 未登録 pxv",
          :path => artists_twt_index_path(
            filename: "latest",
            #hide_day: 30,
            target: ArtistsController::FileTarget::PXV_UNKNOWN_ONLY,
          )
      },
      { :label => "最新ファイル twt",
          :path => artists_twt_index_path(
            filename: "latest",
            hide_day: 30,
            force_disp_day: 90,
            pred: PRED_TWT,
            target:"twt,twt既知,twt未知",
          )
      },
      { :label => "最新ファイル 既知twt",
          :path => artists_twt_index_path(
            filename: "latest",
            hide_day: 30,
            force_disp_day: 90,
            pred: PRED_TWT,
            target:"twt,twt既知",
          )
      },
      { :label => "最新ファイル 既知 pxv",
          :path => artists_twt_index_path(
            filename: "latest",
            hide_day: 30,
            force_disp_day: 90,
            pred: PRED_PXV,
            target:"known_pxv",
          )
      },
      { :label => "最新ファイル 実験pxv",
          :path => artists_twt_index_path(
            filename: "latest",
            hide_day: 30,
            target: ArtistsController::FileTarget::PXV_EXPERIMENT
          )
      },
      { :label => "最新ファイル 実験twt",
          :path => artists_twt_index_path(
            filename: "latest",
            hide_day: 30,
            target: ArtistsController::FileTarget::TWT_EXPERIMENT
          )
      },
      { :label => "-", :path => "" },
      { :label => "最新#{lat_no}ファイル all",
          :path => artists_twt_index_path(
            filename: "latest #{lat_no}",
            hide_day: 60,
            show_times: 2,
            rating: rating_std,
            pred: 8,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
          )
      },
      { :label => "最新#{lat_no}ファイル twt未知",
          :path => artists_twt_index_path(
            filename: "latest #{lat_no}",
            #hide_day: 15,
            show_times: 2,
            force_disp_day: 90,
            #pred: 5,
            target:"twt,twt未知",
          )
      },
      { :label => "最新#{lat_no}ファイル 未登録pxv",
          :path => artists_twt_index_path(
            filename: "latest #{lat_no}",
            #hide_day: 30,
            target: ArtistsController::FileTarget::PXV_UNKNOWN_ONLY,
          )
      },
      { :label => "最新#{lat_no}ファイル twt",
          :path => artists_twt_index_path(
            filename: "latest #{lat_no}",
            hide_day: 30,
            force_disp_day: 90,
            pred: PRED_TWT,
            target:"twt,twt既知,twt未知"
          )
      },
      { :label => "最新#{lat_no}ファイル 既知twt",
          :path => artists_twt_index_path(
            filename: "latest #{lat_no}",
            hide_day: 30,
            force_disp_day: 90,
            pred: PRED_TWT,
            target:"twt,twt既知",
          )
      },
      { :label => "最新#{lat_no}ファイル 既知pxv",
          :path => artists_twt_index_path(
            filename: "latest #{lat_no}",
            hide_day: 30,
            force_disp_day: 90,
            pred: PRED_PXV,
            target:"known_pxv"
          )
      },
      # -----------
      { :label => "-", :path => "" },
      { :label => "全ファイル all",
          :path => artists_twt_index_path(
            filename: "all",
            hide_day: 30,
            show_times: 10,
            pred: 5,
            rating: 80,
            target: ArtistsController::FileTarget::TWT_PXV_ALL,
          )
      },
      { :label => ".", :path => "" },
      { :label => "全ファイル twt未知",
          :path => artists_twt_index_path(
            filename: "all",
            #hide_day: 30,
            show_times: 2,
            url_cnt: 2,
            target: ArtistsController::FileTarget::TWT_UNKNOWN_ONLY
          )
      },
      { :label => "全ファイル 未登録pxv",
          :path => artists_twt_index_path(
            filename: "all",
            #hide_day: 30,
            target: ArtistsController::FileTarget::PXV_UNKNOWN_ONLY
          )
      },
      { :label => ".", :path => "" },
      { :label => "全ファイル twt",
          :path => artists_twt_index_path(
            filename: "all",
            hide_day: 15,
            force_disp_day: 90,
            show_times: 2,
            pred: PRED_TWT,
            target:"twt,twt既知,twt未知"
          )
      },
      { :label => "全ファイル twt既知",
          :path => artists_twt_index_path(
            filename: "all",
            hide_day: 15,
            force_disp_day: 90,
            pred: PRED_TWT,
            target:"twt既知"
          )
      },
      { :label => "全ファイル 既知pxv",
          :path => artists_twt_index_path(
            filename: "all",
            hide_day: 30,
            force_disp_day: 90,
            pred: PRED_PXV,
            target:"known_pxv"
          )
      },
      { :label => "-", :path => "" },
      { :label => "twt(dir-all)",
        :path => artists_twt_index_path(
          target:"twt"
        )
      },
      { :label => "twt(dir-new)", :path => artists_twt_index_path(dir: "new", target:"twt") },
      { :label => "twt(dir-old)", :path => artists_twt_index_path(dir: "old", target:"twt") },
      { :label => "twt(重複ファイル登録)", :path => artists_twt_index_path(dir: "register_dup_files") },
      { :label => "twt(dir-new-list)",
        :path => artists_twt_index_path(dir: "new-list")
      },
      #
      { :label => "-", :path => "" },
      { :label => "ファイルlist",
          :path => artists_twt_index_path(
            filename: "",
          )
      },
      # =====================================
      { :label => "ai1", :path => "" },
      { :label => "T|AI|all in 1 87",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          rating: 87,
          pred: 44,
          hide_within_days: 5,
          num_of_disp: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_1,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{f}～|{w4}週～|予測{p25}～::{w}週|評価{r1}",
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N, #TwittersController::SORT_BY::RATING,
          #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS + "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "T|AI|all in 1 87△auto",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          #page_title: "Twitter [AI] 85△",
          #rating_lt: 100
          rating: 87,
          #hide_within_days: 0, 
          num_of_disp: 5,
          pred: 55,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_1,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_AUTO,
          sort_by: TwittersController::SORT_BY::SORT_PRED_DESC,
          #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS + "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "T|AI|all in 1 83△アクセス日順、GRP:登録日",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          #page_title: "Twitter [AI] 80△",
          #rating_lt: 100
          rating: 83,
          #hide_within_days: 30,
          num_of_disp: 5,
          created_at: 180,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_1,
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_REGISTERED,
          #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS + "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          #step: -3,
          #num_of_times: 4,
          #ex_pxv: false,
          thumbnail: ""
        ) 
      },
      # ----------------------------
      { :label => "-", :path => "" },
      { :label => "T/手/all in 1 85",
        :path => twitters_path(
          target: Twitter::DRAWING_METHOD::DM_HAND,#"手描き",
          page_title: "twt/手 85 ",
          #rating_lt: 100
          rating: 85,
          hide_within_days: 180,#90, 
          num_of_disp: 5,
          pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_1,
          #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS + "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          #step: -3,
          #num_of_times: 4,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{restrict}|{r}::{am}ヶ月({aw}週)",
          no_pxv: true,
          thumbnail: ""
        ) 
      },
      # ----------------------------
      { :label => "-", :path => "" },
      { :label => "AI/all in 1 95",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_1,
            #page_title: "",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            group_by: ArtistsController::GROUP_TYPE::GROUP_SPEC, #ArtistsController::GROUP_TYPE::GROUP_R_A_P,
            group_spec: "{restrict}|{r}||{am}ヶ月({aw}週)",
            sort_by: ArtistsController::SORT_TYPE::SORT_RATING_O2N,
            #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS, #+ "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
            rating: 95,
            #step: 1,
            #num_of_times: 5,
            display_number: 5,
            last_access_datetime: 7,
            thumbnail: false,
          )
      },
      { :label => "AI/all in 1 80",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_1,
            #page_title: "",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            sort_by: ArtistsController::SORT_TYPE::SORT_RATING_O2N,
            group_by: ArtistsController::GROUP_TYPE::GROUP_ACCESS_OLD_TO_NEW,
            #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS, #+ "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
            rating: 80,#85,
            #step: 1,
            #num_of_times: 5,
            display_number: 5,
            last_access_datetime: 60,
            thumbnail: false,
          )
      },
      # ----------------------------
      { :label => "-", :path => "" },
      { :label => "手/all in 1 85",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_1,
            #page_title: "",
            exclude_ai: "true",
            #ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            sort_by: ArtistsController::SORT_TYPE::SORT_RATING_O2N,
            group_by: ArtistsController::GROUP_TYPE::GROUP_RATING,#GROUP_ACCESS_OLD_TO_NEW,
            #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS, #+ "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
            rating: 85,
            #step: 1,
            #num_of_times: 5,
            display_number: 3,
            last_access_datetime: 60,
            thumbnail: false,
          )
      },
      { :label => "-", :path => "" },
      { :label => "Twitter url list",
          :path => twitters_path(
            #page_title: "url list 80",
            mode: TwittersController::ModeEnum::MODE_FILE,
            todo_cnt: 0,
            filename: "all",
            rating: 85,
            hide_within_days: 60,
            num_of_disp: 3,
            #pred: 4,
            no_pxv: true,
            #thumbnail: "t"
          )
      },
      { :label => "Twitter url list [AI]",
          :path => twitters_path(
            #page_title: "url list 80",
            mode: TwittersController::ModeEnum::MODE_FILE,
            #todo_cnt: 1,#0,
            
            target: Twitter::DRAWING_METHOD::DM_AI,
            filename: "thismonth",
            hide_within_days: 0,
            num_of_disp: 4,
            grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_AUTO,
            sort_by: TwittersController::SORT_BY::RATING,
            #pred: 4,
            #no_pxv: true,
            #thumbnail: "t"
          )
      },
      { :label => "-", :path => "" },
      { :label => "pxv url list (all)",
          :path => artists_path(
            page_title: "pxv url list (all)",
            file: ArtistsController::MethodEnum::URL_LIST,
            sort_by: "予測▽", 
            group_by: ArtistsController::GROUP_TYPE::GROUP_STAT_RAT_R18,
            #exclude_ai: "true",
            #status: "「長期更新なし」を除外",
            #point: 1, 
            prediction: 5,
            #recent_filenum: 5,
            rating: 86,
            last_access_datetime: 30,
            force_disp_day: 150,
            display_number: 11,
            #year: 2023,
            thumbnail: false
          )
      },
      { :label => "pxv url list txt(latest)",
          :path => artists_path(
            page_title: "pxv url list txt", 
            file: ArtistsController::MethodEnum::URL_LIST,
            filename: "latest",
            sort_by: "予測▽", 
            group_by: ArtistsController::GROUP_TYPE::GROUP_FEAT_STAT_RAT,
            #exclude_ai: "true",
            #status: "「長期更新なし」を除外",
            #point: 1, 
            prediction: 11,
            #recent_filenum: 5,
            rating: 85,
            last_access_datetime: 30,
            force_disp_day: 90,
            display_number: 11,
            #year: 2023,
            thumbnail: false
          )
      },
      # =====================================
      { :label => "unified t [ai]", :path => "" },
      { :label => "Twitter [AI] 90 (1回)[5]",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "Twitter [AI] 90 (1回)[5]",
          rating: 90,
          #hide_within_days: 0, 
          num_of_disp: 5,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          step: 1,
          num_of_times: 1,
          ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [AI] 87 (+3ずつ * 4回) 予測/アクセス [3つ]",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "Twitter [AI] 87 (+3 * 4) 予測/アクセス [3]",
          rating: 87,
          #hide_within_days: 0, 
          num_of_disp: 3,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS + "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          step: -3,
          num_of_times: 4,
          ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [AI] 90 (+5ずつ * 2回)[5枚]",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "AI 90 (+5 * 2)",
          rating: 90,
          #hide_within_days: 0, 
          num_of_disp: 5,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          step: -5,
          num_of_times: 2,
          ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [AI] 88 (1回)[6]",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "Twitter [AI] 88 (1回)[6]",
          rating: 88,
          #hide_within_days: 0, 
          num_of_disp: 6,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          step: 1,
          num_of_times: 1,
          ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [AI] 86 (+1 * 5) 予測/アクセス [2]",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "Twitter [AI] 86 (+1 * 5) 予測/アクセス [2]",
          rating: 86,
          #hide_within_days: 0, 
          num_of_disp: 2,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS + "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          step: -1,
          num_of_times: 5,
          ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [AI] 85 (1ずつ, 3回) アクセス [3つ]",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "AI 85 (1ずつ、3回) [3つ]",
          rating: 85,
          #hide_within_days: 0,
          num_of_disp: 3,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS, #+ "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          step: -1,
          num_of_times: 3,
          ex_pxv: false,
          thumbnail: ""
        ) 
      },
      # ----------------------------
      { :label => "-", :path => "" },
      { :label => "Twitter [AI] 87 (+1 * 3) 予測/アクセス [3]",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "Twitter [AI] 87 (+1 * 3) 予測/アクセス [3]",
          rating: 87,
          #hide_within_days: 0, 
          num_of_disp: 3,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS + "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          step: -1,
          num_of_times: 3,
          ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [AI] 80 (+1 * 5)アクセス[3]",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "AI 80 (+1 * 5) アクセス [3]",
          rating: 80,
          #hide_within_days: 0, 
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS, #+ "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
          step: -1,
          num_of_times: 5,
          num_of_disp: 3,
          ex_pxv: false,
          thumbnail: ""
        ) 
      },
      { :label => "unified t [手]", :path => "" },
      { :label => "-", :path => "" },
      { :label => "Twitter [手描き] 90 (-5 * 1)[5]",
        :path => twitters_path(
          target: "手描き",
          #page_title: "手描き 95",
          rating: 90,
          hide_within_days: 30,
          num_of_disp: 5,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          step: 5,
          num_of_times: 1,
          ex_pxv: true,#false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [手描き] 95 (-5 * 2)[5]",
        :path => twitters_path(
          target: "手描き",
          #page_title: "手描き 95",
          rating: 95,
          hide_within_days: 30,
          num_of_disp: 5,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          step: 5,
          num_of_times: 2,
          ex_pxv: true,#false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [手描き] 95",
        :path => twitters_path(
          target: "手描き",
          page_title: "手描き 95",
          rating: 95,
          hide_within_days: 15,
          num_of_disp: 3,
          #pred: 5,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          step: 1,
          num_of_times: 10,
          ex_pxv: true,#false,
          thumbnail: ""
        ) 
      },
      { :label => "Twitter [手描き] 85",
        :path => twitters_path(
          target: "手描き",
          page_title: "手描き 85",
          rating: 85,
          rating_lt: 88,
          hide_within_days: 15,
          num_of_disp: 3,
          pred: 10,
          #force_disp_day: 10,
          mode: TwittersController::ModeEnum::MODE_ALL_IN_ONE,
          step: 3,
          num_of_times: 3,
          ex_pxv: true,#false,
          thumbnail: ""
        ) 
      },
      # ----------------------------
      { :label => "-", :path => "" },
      # ----------------------------
      { :label => "unified p [ai]", :path => "" },
      { :label => "🅿️ [AI] 90 (-1ずつ5回)[2個]アクセス順のみ",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_ONE,
            #page_title: "pxv [AI] all in one 85",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS, #+ "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
            rating: 90,#85,
            step: 1,
            num_of_times: 5,
            display_number: 2,
            last_access_datetime: 30,
            thumbnail: false,
          )
      },
      { :label => "🅿️ [AI] 95 (-5ずつ * 3回)[2つ]アクセス順のみ",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_ONE,
            #page_title: "pxv [AI] all in one ",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS,
            rating: 95,
            step: 5,
            num_of_times: 3,
            display_number: 2,
            last_access_datetime: 30,
            thumbnail: false,
          )
      },
      { :label => "-", :path => "" },
      { :label => "pxv [AI] 99 (-1 * 4)[3]",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_ONE,
            page_title: "pxv [AI] 99 (-1 * 4)[3]",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            #prediction: 6,
            rating: 99,
            step: 1,
            num_of_times: 4,
            display_number: 3,
            last_access_datetime: 5,
            thumbnail: false,
          )
      },
      { :label => "pxv [AI] 90 (0 * 1)[5]",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_ONE,
            page_title: "pxv [AI] 90 (0 * 1)",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            #prediction: 6,
            rating: 90,
            step: 0,
            num_of_times: 1,
            display_number: 5,
            last_access_datetime: 7,
            thumbnail: false,
          )
      },
      { :label => "pxv [AI] 95 (-5 * 3)[5]",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_ONE,
            page_title: "pxv [AI] all in one 95",
            exclude_ai: "",
            ai: true,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            rating: 95,
            step: 5,
            num_of_times: 3,
            display_number: 5,
            last_access_datetime: 7,
            thumbnail: false,
          )
      },
      { :label => "unified p [手]", :path => "" },
      { :label => "-", :path => "" },
      { :label => "pxv [手描き] 95 (-5 * 2)[5]",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_ONE,
            page_title: "pxv all in one 95 手描き",
            exclude_ai: "true",
            ai: false,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            rating: 95,
            display_number: 5,
            last_access_datetime: 30,
            prediction: 4,
            step: 5,
            num_of_times: 2,
            thumbnail: false,
          )
      },
      { :label => "pxv [手描き] 89 (-1ずつ * 4回)[4つ]",
          :path => artists_path(
            file: ArtistsController::MethodEnum::MODE_ALL_IN_ONE,
            page_title: "pxv [手描き] 85 (-1 * 3)",
            exclude_ai: "true",
            ai: false,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            rating: 89,
            display_number: 4,
            last_access_datetime: 30,
            prediction: 5,
            step: 1,
            num_of_times: 4,
            thumbnail: false,
          )
      },
      { :label => "pxv ご無沙汰",
          :path => artists_path(
            page_title: "pxv ご無沙汰",
            #exclude_ai: "true",
            #ai: false,
            sort_by: ArtistsController::SORT_TYPE::SORT_RATING,
            group_by: ArtistsController::GROUP_TYPE::GROUP_ACCESS_OLD_TO_NEW,
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            prediction: 11,
            rating: 80,
            display_number: 5,
            last_access_datetime: 60,
            thumbnail: false,
          )
      },
      # ----------------------------
      { :label => "pxv artwork", :path => "" },
      { :label => "pxv artwork id リスト",
          :path => artists_twt_index_path(
            filename: "all",
            target: ArtistsController::FileTarget::PXV_ARTWORK_LIST
          )
      },
      # ----------------------------
      { :label => "twt AI", :path => "" },
      { :label => "Twitter[AI] 90", :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "AI 90",
          rating: 90,
          hide_within_days: 2,
          num_of_disp: NUM_OF_DISP,
          pred: 13,
          force_disp_day: 18,
          mode: "patrol",
          thumbnail: "t"
        )
      },
      { :label => "Twitter[AI] 87 新参",
        :path => twitters_path(
          
          target: Twitter::DRAWING_METHOD::DM_AI,
          page_title: "AI 87",
          rating: 87,
          hide_within_days: 2,
          num_of_disp: 15,
          #pred: 13, 
          #force_disp_day: 18,
          #ul_freq: -500,
          created_at: 90,
          mode: "patrol",
          group_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,#GRP_SORT_AUTO,
          grp_sort_spec: "{r5}|{w4}週|予測{p25}～::{w}週|評価{r1}",
          sort_by: TwittersController::SORT_BY::SORT_PRED_DESC,
          thumbnail: ""
        )
      },
      # ----------------------------
      { :label => "twitter ", :path => "" },
      { :label => "Twitter[パクリ] ご無沙汰 1",
        :path => twitters_path(
          page_title: "ご無沙汰 1",
          target: "パクリ",
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,#"access",
          rating: 80,
          hide_within_days: 5,
          num_of_disp: 3,
          mode: "patrol",
          thumbnail: "t",
        )
      },
      { :label => "Twitter[パクリ] ご無沙汰 2",
        :path => twitters_path(
          page_title: "ご無沙汰 2",
          target: "パクリ",
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,#"access",
          rating: 31,
          hide_within_days: 14,
          num_of_disp: 3,
          mode: "patrol",
          thumbnail: "t",
        )
      },
      { :label => "-", :path => "" },
      { :label => "Twitter[手描き] 95",
        :path => twitters_path(
          page_title: "手描き 95", 
          rating: 95,
          hide_within_days: 45, 
          num_of_disp: 4,
          pred: 5,
          mode: "hand", 
          sort_by: TwittersController::SORT_BY::SORT_ACCESS_O2N,
          thumbnail: "t"
        )
      },
      { :label => "-", :path => "" },
      { :label => "Twitter 同一",
        :path => twitters_path(
          page_title: "同一", 
          num_of_disp: 10,
          mode: "同一", 
          thumbnail: "t"
        )
      },
      { :label => "Twitter 紐づけなし",
        :path => twitters_path(
          page_title: "xx", 
          num_of_disp: NUM_OF_DISP,
          mode: TwittersController::ModeEnum::MODE_UNASSOCIATED_TWT_ACNT,
          thumbnail: "t"
        )
      },
      { :label => "-", :path => "" },
      { :label => "Twitter pxv更新なし",
        :path => twitters_path(
          page_title: "Twitter pxv更新なし", 
          rating: 90,
          hide_within_days: 30, 
          num_of_disp: 3,
          pred: 5,
          mode: "no_pxv", 
          sort_by: "access",
          thumbnail: "t"
        )
      },
      # ----------------------------
      { :label => "pxv AI", :path => "" },
      { :label => "pxv AI 100",
        :path => artists_path(
          page_title: "AI 100",
          sort_by: "予測▽",
          group_by: ArtistsController::GROUP_TYPE::GROUP_R_REST,
          exclude_ai: "",
          ai: true,
          status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
          prediction: 6,
          rating: 100,
          last_access_datetime: 5,
          display_number: 8,
          thumbnail: true
        )
      },
      { :label => "pxv AI 95",
        :path => artists_path(
          page_title: "AI 95",
          sort_by: "予測▽",
          group_by: ArtistsController::GROUP_TYPE::GROUP_R_REST,
          exclude_ai: "",
          ai: true,
          status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
          prediction: 7,
          rating: 95,
          last_access_datetime: 6,
          display_number: 7,
          thumbnail: true
        )
      },
      { :label => "pxv AI ご無沙汰 90",
        :path => artists_path(
          page_title: "ご無沙汰 ai 90", 
          sort_by: "access_date_X_last_ul_datetime", 
          group_by: ArtistsController::GROUP_TYPE::GROUP_R_REST,
          ai: true,
          status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
          point: 0, 
          prediction: 0, 
          rating: 90,
          last_access_datetime: 60, 
          display_number: 3, 
          year: 0, 
          thumbnail: true
        )
      },
      { :label => "-", :path => "" },
      { :label => "pxv 未設定 AIチェック",
          :path => artists_path(
            page_title: "未設定 AIチェック", 
            sort_by: "id", 
            #group_by: "", 
            exclude_ai: "true",
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            #point: 1, 
            prediction: 5,
            recent_filenum: 9,
            rating: 0,
            last_access_datetime: 7,
            display_number: 7,
            #year: 2023, 
            thumbnail: true
          )
      },
      { :label => "pxv 評価未設定 AI設定済み",
          :path => artists_path(
            page_title: "評価未設定 AI設定済み", 
            sort_by: "id", 
            #group_by: "", 
            ai: true,
            #status: "「長期更新なし」を除外",
            #point: 1, 
            #prediction: 0, 
            #recent_filenum: 10,
            rating: 0, 
            #last_access_datetime: 0, 
            display_number: 10, 
            #year: 2023, 
            thumbnail: true
          )
      },
      { :label => "-", :path => "" },
      { :label => "pxv AI 長期更新なし さかのぼり用",
        :path => artists_path(
          page_title: "長期更新なし ai さかのぼり用", 
          sort_by: "last_ul_date", 
          group_by: "rating",
          ai: true,
          status: "長期更新なし",
          reverse_status: "「さかのぼり済」を除く",
          #point: 0, 
          #prediction: 0, 
          rating: 85,
          last_access_datetime: 45,
          display_number: 2, 
          #year: 0, 
          thumbnail: false
        )
      },
      { :label => "pxv AI  さかのぼり用 投稿日古いやつ",
        :path => artists_path(
          page_title: " ai さかのぼり用 投稿日古いやつ", 
          sort_by: "last_ul_date", 
          group_by: "rating",
          ai: true,
          #status: "長期更新なし",
          reverse_status: "「さかのぼり済」を除く",
          #point: 0, 
          #prediction: 0, 
          rating: 85,
          last_access_datetime: 45,
          last_ul_datetime: 90,
          display_number: 2, 
          #year: 0, 
          thumbnail: false
        )
      },
      { :label => "pxv AI 停止（再開チェック用）",
        :path => artists_path(
          page_title: "pxv AI 停止（再開チェック用）", 
          sort_by: "last_ul_date", 
          group_by: "rating",
          ai: true,
          status: "停止",
          #reverse_status: "「さかのぼり済」を除く",
          #point: 0, 
          #prediction: 0, 
          rating: 80,
          last_access_datetime: 60,
          display_number: 3, 
          #year: 0, 
          thumbnail: false
        )
      },
      # ----------------------------
      { :label => "pxv", :path => "" },
      #
      { :label => "-", :path => "" },
      { :label => "pxvファイル数多い、ご無沙汰、手書き",
          :path => artists_path(
            page_title: "pxvファイル数多い、ご無沙汰、手書き", 
            sort_by: "last_ul_date",
            group_by: "rating",
            exclude_ai: "true",
            #status: "「長期更新なし」を除外",
            #point: 1,
            #prediction: 8,
            #force_disp_day: 90,
            rating: 80,
            #r18: "R18",
            amount_gt: 400,
            last_access_datetime: 90,
            display_number: 9, 
            thumbnail: true
          ) 
      },
      { :label => "-", :path => "" },
      { :label => "pxv 高評価85 R18",
          :path => artists_path(
            page_title: "高評価85 R18", 
            sort_by: "予測▽", #"last_ul_date",#
            group_by: "last_ul_datetime_ym旧→新",#"last_ul_datetime_ym",#"評価+年齢制限", 
            exclude_ai: "true",
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            #point: 1,
            prediction: 8,
            force_disp_day: 90,
            rating: 85,
            r18: "R18",
            last_access_datetime: 30,
            display_number: 5, 
            thumbnail: true
          ) 
      },
      { :label => "pxv 高評価85",
          :path => artists_path(
            page_title: "高評価85", 
            sort_by: "予測▽", 
            group_by: ArtistsController::GROUP_TYPE::GROUP_R_REST, 
            exclude_ai: "true",
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            #point: 1,
            prediction: 8,
            force_disp_day: 90,
            rating: 85, 
            last_access_datetime: 30, 
            display_number: 5, 
            thumbnail: true
          ) 
      },
      #
      { :label => "-", :path => "" },
      { :label => "pxv 未設定 予測",
          :path => artists_path(
            page_title: "未設定 予測", 
            sort_by: "予測▽", 
            group_by: "last_ul_datetime_y", 
            exclude_ai: "true",
            status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,#"「長期更新なし」を除外",
            #point: 1, 
            prediction: -10, 
            rating: 0, 
            last_access_datetime: 7, 
            display_number: 1, 
            #year: 2023, 
            thumbnail: true
          )
      },
      { :label => "pxv 更新なし（twtチェック）",
          :path => artists_path(
            page_title: "pxv 更新なし(twtチェック)",
            sort_by: "last_ul_date",
            group_by: ArtistsController::GROUP_TYPE::GROUP_R_REST, 
            status: "長期更新なし",
            twt: "true",
            rating: 85,
            display_number: 3,
            last_access_datetime: 90, 
            thumbnail: true,
          )
      },
      { :label => "pxv 更新なし（twt有無チェック）",
          :path => artists_path(
            file: ArtistsController::MethodEnum::TWT_DB_UNREGISTERED_TWT_ID, #"twt未登録twt id",
            page_title: "pxv 更新なし(twt有無チェック)",
            #sort_by: "last_ul_date",
            group_by: ArtistsController::GROUP_TYPE::GROUP_R_REST, 
            status: "長期更新なし",
            #twt: "false",
            rating: 80,
            display_number: 3,
            last_access_datetime: 0, 
            thumbnail: true,
          )
      },
      { :label => "pxv 更新なし さかのぼり",
          :path => artists_path(
            page_title: "pxv 更新なし さかのぼり",
            sort_by: "last_ul_date",
            group_by: ArtistsController::GROUP_TYPE::GROUP_R_REST, 
            status: "長期更新なし",
            reverse_status: "さかのぼり中",
            rating: 90,
            display_number: 5,
            last_access_datetime: 30, 
            thumbnail: true,
          )
      },
      # ----------------------------
      { :label => "Pxv artworks", :path => "" },
      { :label => "Pxv artworks", :path => pxv_artworks_path },
      # ----------------------------
      { :label => "nje", :path => "" },
      { :label => "nje", :path => artists_nje_index_path },
      # ----------------------------
      { :label => "djn", :path => "" },
      { :label => "djn", :path => artists_djn_index_path },
      # ----------------------------
      { :label => "Tweet", :path => "" },
      { :label => "Tweet", :path => tweets_path },
      { :label => "Tweet status:#{Tweet::StatusEnum::VIDEO}", :path => tweets_path(status: Tweet::StatusEnum::VIDEO) },
      { :label => "Tweet url list",
          :path => tweets_path(
            #page_title: "Tweets",
            mode: TweetsController::ModeEnum::URL_LIST,
            filename: "latest 5",
            hide_within_days: 7,
            rating: 85,
            target: Twitter::DRAWING_METHOD::DM_AI,
          )
      },
      { :label => "Tweet summary",
          :path => tweets_path(
            #page_title: "Tweets",
            mode: TweetsController::ModeEnum::SUMMARY,
            #filename: "all",
            #hide_within_days: 180,
            #rating: rating_std,
          )
      },
      { :label => "Tweet #{TweetsController::ModeEnum::URL_UNACCESSIBLE} summary",
          :path => tweets_path(
            mode: TweetsController::ModeEnum::URL_UNACCESSIBLE,
          )
      },
      { :label => "Tweet #{TweetsController::ModeEnum::TO_BE_OBTAIN} list",
          :path => tweets_path(
            mode: TweetsController::ModeEnum::TO_BE_OBTAIN,
          )
      },
      
      # ----------------------------
      { :label => "検索", :path => "" },
      { :label => "pxv 検索",
        :path => artists_path(
            file: ArtistsController::MethodEnum::METHOD_SEARCH,
            search_word: " 1234 ",
            target_col: Artist::C_ARTIST_TARGET_AUTO,
            match_method: Artist::C_ARTIST_MATCH_AUTO,
            #file: ArtistsController::MethodEnum::MODE_ALL_IN_1,
            #page_title: "",
            #exclude_ai: "",
            #ai: true,
            #status: ArtistsController::Status::EXCLD_NO_UPDATES_AND_DONE,
            group_by: ArtistsController::GROUP_TYPE::GROUP_SPEC,
            group_spec: "{status}{r}||{am}ヶ月({aw}週)|{p10}",
            sort_by: ArtistsController::SORT_TYPE::SORT_RATING_O2N,#SORT_ACCESS_OLD_TO_NEW,
            #aio: TwittersController::GRP_SORT::GRP_SORT_ACCESS, #+ "|" + TwittersController::GRP_SORT::GRP_SORT_PRED,
            #rating: 90,
            #step: 1,
            #num_of_times: 5,
            display_number: 11,
            #last_access_datetime: 7,#3,
            thumbnail: false,
          )
      },
      { :label => "Twitter[検索]",
        :path => twitters_path(
          page_title: "🔍️", 
          mode: TwittersController::ModeEnum::MODE_SEARCH, 
          select_max: 22,
          grp_sort_by: TwittersController::GRP_SORT::GRP_SORT_SPEC,
          grp_sort_spec: "{dm}::{r}",
          search_word: "test", 
          thumbnail: ""
        )
      },

      # ----------------------------
      { :label => "", :path => "" },
      { :label => "User", :path => users_path },
      { :label => "Book", :path => books_path },
      { :label => "Help", :path => help_path },
      { :label => "Test", :path => test_path },
    ]
    @message = "This is a test site of Ruby on Rails."
  end

  def help
  end

end


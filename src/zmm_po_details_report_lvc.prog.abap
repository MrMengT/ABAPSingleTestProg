REPORT zmm_po_details_report_lvc.

* 表声明
TABLES: ekko, ekpo, makt, lfa1.

* 数据类型定义
TYPES: BEGIN OF ty_output,
         ebeln TYPE ekko-ebeln,    " 采购订单号
         ebelp TYPE ekpo-ebelp,    " 采购订单行号
         statu TYPE ekpo-statu,    " 行项目状态
         aedat TYPE ekko-aedat,    " 创建日期
         ernam TYPE ekko-ernam,    " 创建者
         lifnr TYPE ekko-lifnr,    " 供应商号
         name1 TYPE lfa1-name1,    " 供应商名称
         matnr TYPE ekpo-matnr,    " 物料号
         maktx TYPE makt-maktx,    " 物料描述
         menge TYPE ekpo-menge,    " 数量
         meins TYPE ekpo-meins,    " 单位
         netpr TYPE ekpo-netpr,    " 净价
         peinh TYPE ekpo-peinh,    " 价格单位
         netwr TYPE ekpo-netwr,    " 行项目净值
         waers TYPE ekko-waers,    " 货币
       END OF ty_output.

* 内表和工作区声明
DATA: gt_output TYPE TABLE OF ty_output,
      gs_output TYPE ty_output.

* ALV LVC相关变量
DATA: gt_fieldcat TYPE lvc_t_fcat,
      gs_fieldcat TYPE lvc_s_fcat,
      gs_layout   TYPE lvc_s_layo,
      gt_sort     TYPE lvc_t_sort,
      gs_sort     TYPE lvc_s_sort.

* 选择屏幕
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
SELECT-OPTIONS: s_ebeln FOR ekko-ebeln,    " 采购订单号范围
                s_ebelp FOR ekpo-ebelp,    " 采购订单行号范围
                s_lifnr FOR ekko-lifnr,    " 供应商号范围
                s_matnr FOR ekpo-matnr,    " 物料号范围
                s_aedat FOR ekko-aedat.    " 创建日期范围
SELECTION-SCREEN END OF BLOCK b1.

* 主程序
START-OF-SELECTION.
  PERFORM get_data.
  PERFORM prepare_alv.
  PERFORM display_alv.

*&---------------------------------------------------------------------*
*&      Form  GET_DATA
*&---------------------------------------------------------------------*
FORM get_data.
  SELECT ekko~ebeln ekko~aedat ekko~ernam ekko~lifnr ekko~waers
         ekpo~ebelp ekpo~statu ekpo~matnr ekpo~menge ekpo~meins
         ekpo~netpr ekpo~peinh ekpo~netwr
         lfa1~name1
         makt~maktx
    INTO CORRESPONDING FIELDS OF TABLE gt_output
    FROM ekko
    INNER JOIN ekpo ON ekko~ebeln = ekpo~ebeln
    LEFT JOIN lfa1 ON ekko~lifnr = lfa1~lifnr
    LEFT JOIN makt ON ekpo~matnr = makt~matnr
                   AND makt~spras = sy-langu
    WHERE ekko~ebeln IN s_ebeln
      AND ekpo~ebelp IN s_ebelp
      AND ekko~lifnr IN s_lifnr
      AND ekpo~matnr IN s_matnr
      AND ekko~aedat IN s_aedat
    ORDER BY ekko~ebeln ekpo~ebelp.

  IF gt_output IS INITIAL.
    MESSAGE '未找到符合条件的数据' TYPE 'S' DISPLAY LIKE 'E'.
    STOP.
  ENDIF.
ENDFORM.                    " GET_DATA

*&---------------------------------------------------------------------*
*&      Form  PREPARE_ALV
*&---------------------------------------------------------------------*
FORM prepare_alv.
  " 设置布局
  PERFORM set_layout.

  " 设置字段目录
  PERFORM set_fieldcatalog.

  " 设置排序
  PERFORM set_sort.
ENDFORM.                    " PREPARE_ALV

*&---------------------------------------------------------------------*
*&      Form  SET_LAYOUT
*&---------------------------------------------------------------------*
FORM set_layout.
  gs_layout-zebra      = 'X'.           " 斑马线样式
  gs_layout-cwidth_opt = 'X'.           " 优化列宽
  gs_layout-sel_mode   = 'A'.           " 选择模式
  gs_layout-grid_title = '采购订单明细报表'. " 标题
ENDFORM.                    " SET_LAYOUT

*&---------------------------------------------------------------------*
*&      Form  SET_FIELDCATALOG
*&---------------------------------------------------------------------*
FORM set_fieldcatalog.
  PERFORM build_fieldcatalog USING:
    'EBELN' '采购订单号' 'EKKO' 'EBELN' '10' 'X' ' ',
    'EBELP' '行项目' 'EKPO' 'EBELP' '5' 'X' ' ',
    'STATU' '状态' 'EKPO' 'STATU' '5' ' ' ' ',
    'AEDAT' '创建日期' 'EKKO' 'AEDAT' '10' ' ' ' ',
    'ERNAM' '创建者' 'EKKO' 'ERNAM' '12' ' ' ' ',
    'LIFNR' '供应商编号' 'EKKO' 'LIFNR' '10' ' ' ' ',
    'NAME1' '供应商名称' 'LFA1' 'NAME1' '20' ' ' ' ',
    'MATNR' '物料号' 'EKPO' 'MATNR' '18' ' ' ' ',
    'MAKTX' '物料描述' 'MAKT' 'MAKTX' '30' ' ' ' ',
    'MENGE' '数量' 'EKPO' 'MENGE' '13' ' ' 'X',
    'MEINS' '单位' 'EKPO' 'MEINS' '5' ' ' ' ',
    'NETPR' '净价' 'EKPO' 'NETPR' '13' ' ' 'X',
    'PEINH' '价格单位' 'EKPO' 'PEINH' '10' ' ' ' ',
    'NETWR' '行项目净值' 'EKPO' 'NETWR' '15' ' ' 'X',
    'WAERS' '货币' 'EKKO' 'WAERS' '5' ' ' ' '.
ENDFORM.                    " SET_FIELDCATALOG

*&---------------------------------------------------------------------*
*&      Form  BUILD_FIELDCATALOG
*&---------------------------------------------------------------------*
FORM build_fieldcatalog USING p_fieldname p_text p_tabname p_field p_outputlen p_key p_do_sum.
  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname  = p_fieldname.
  gs_fieldcat-reptext    = p_text.
  gs_fieldcat-coltext    = p_text.
  gs_fieldcat-scrtext_l  = p_text.
  gs_fieldcat-scrtext_m  = p_text.
  gs_fieldcat-scrtext_s  = p_text.
  gs_fieldcat-ref_table  = p_tabname.
  gs_fieldcat-ref_field  = p_field.
  gs_fieldcat-outputlen  = p_outputlen.
  gs_fieldcat-key        = p_key.
  gs_fieldcat-do_sum     = p_do_sum.

  " 特殊字段处理
  CASE p_fieldname.
    WHEN 'MENGE' OR 'NETPR' OR 'NETWR'.
      gs_fieldcat-just = 'R'.  " 右对齐
      gs_fieldcat-decimals = 2.
  ENDCASE.

  APPEND gs_fieldcat TO gt_fieldcat.
ENDFORM.                    " BUILD_FIELDCATALOG

*&---------------------------------------------------------------------*
*&      Form  SET_SORT
*&---------------------------------------------------------------------*
FORM set_sort.
  CLEAR gs_sort.
  gs_sort-spos      = 1.
  gs_sort-fieldname = 'EBELN'.
  gs_sort-up        = 'X'.
  APPEND gs_sort TO gt_sort.

  CLEAR gs_sort.
  gs_sort-spos      = 2.
  gs_sort-fieldname = 'EBELP'.
  gs_sort-up        = 'X'.
  APPEND gs_sort TO gt_sort.
ENDFORM.                    " SET_SORT

*&---------------------------------------------------------------------*
*&      Form  DISPLAY_ALV
*&---------------------------------------------------------------------*
FORM display_alv.
  DATA: lv_repid TYPE sy-repid.

  lv_repid = sy-repid.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      i_callback_program       = lv_repid
*      i_callback_pf_status_set = 'SET_PF_STATUS'
*      i_callback_user_command  = 'USER_COMMAND'
      is_layout_lvc            = gs_layout
      it_fieldcat_lvc          = gt_fieldcat
      it_sort_lvc              = gt_sort
      i_save                   = 'A'
    TABLES
      t_outtab                 = gt_output
    EXCEPTIONS
      program_error            = 1
      OTHERS                   = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.
ENDFORM.                    " DISPLAY_ALV

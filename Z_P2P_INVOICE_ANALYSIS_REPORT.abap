*&---------------------------------------------------------------------*
*& Report  : Z_P2P_INVOICE_ANALYSIS_REPORT
*& Author  : Ujjawal Kumar Jha
*& Purpose : Advanced Vendor Invoice Analysis (P2P Process)
*&---------------------------------------------------------------------*

REPORT z_p2p_invoice_analysis_report LINE-SIZE 255.

TYPES: BEGIN OF ty_data,
         bukrs  TYPE bukrs,
         lifnr  TYPE lifnr,
         name1  TYPE name1_gp,
         belnr  TYPE belnr_d,
         gjahr  TYPE gjahr,
         budat  TYPE budat,
         dmbtr  TYPE dmbtr,
         waers  TYPE waers,
         status TYPE char12,
       END OF ty_data.

DATA: gt_data TYPE STANDARD TABLE OF ty_data,
      gs_data TYPE ty_data.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
SELECT-OPTIONS:
  s_bukrs FOR gs_data-bukrs OBLIGATORY,
  s_lifnr FOR gs_data-lifnr,
  s_budat FOR gs_data-budat.

PARAMETERS:
  p_open   AS CHECKBOX DEFAULT 'X',
  p_clear  AS CHECKBOX DEFAULT 'X'.
SELECTION-SCREEN END OF BLOCK b1.

INITIALIZATION.
  text-001 = 'Invoice Selection'.

START-OF-SELECTION.

  PERFORM fetch_open_data.
  PERFORM fetch_cleared_data.
  PERFORM fetch_vendor_names.

  IF gt_data IS INITIAL.
    MESSAGE 'No data found' TYPE 'I'.
    EXIT.
  ENDIF.

  PERFORM display_alv.

FORM fetch_open_data.

  DATA: lt_bsik TYPE STANDARD TABLE OF bsik,
        ls_bsik TYPE bsik.

  IF p_open = 'X'.
    SELECT bukrs lifnr belnr gjahr budat dmbtr waers
      FROM bsik
      INTO TABLE lt_bsik
      WHERE bukrs IN s_bukrs
        AND lifnr IN s_lifnr
        AND budat IN s_budat.

    LOOP AT lt_bsik INTO ls_bsik.
      CLEAR gs_data.
      MOVE-CORRESPONDING ls_bsik TO gs_data.
      gs_data-status = 'Open'.
      APPEND gs_data TO gt_data.
    ENDLOOP.
  ENDIF.

ENDFORM.

FORM fetch_cleared_data.

  DATA: lt_bsak TYPE STANDARD TABLE OF bsak,
        ls_bsak TYPE bsak.

  IF p_clear = 'X'.
    SELECT bukrs lifnr belnr gjahr budat dmbtr waers
      FROM bsak
      INTO TABLE lt_bsak
      WHERE bukrs IN s_bukrs
        AND lifnr IN s_lifnr
        AND budat IN s_budat.

    LOOP AT lt_bsak INTO ls_bsak.
      CLEAR gs_data.
      MOVE-CORRESPONDING ls_bsak TO gs_data.
      gs_data-status = 'Cleared'.
      APPEND gs_data TO gt_data.
    ENDLOOP.
  ENDIF.

ENDFORM.

FORM fetch_vendor_names.

  DATA: lt_lfa1 TYPE STANDARD TABLE OF lfa1,
        ls_lfa1 TYPE lfa1.

  SELECT lifnr name1
    FROM lfa1
    INTO TABLE lt_lfa1
    FOR ALL ENTRIES IN gt_data
    WHERE lifnr = gt_data-lifnr.

  LOOP AT gt_data INTO gs_data.
    READ TABLE lt_lfa1 INTO ls_lfa1 WITH KEY lifnr = gs_data-lifnr.
    IF sy-subrc = 0.
      gs_data-name1 = ls_lfa1-name1.
      MODIFY gt_data FROM gs_data.
    ENDIF.
  ENDLOOP.

ENDFORM.

FORM display_alv.

  DATA: lo_alv TYPE REF TO cl_salv_table,
        lo_cols TYPE REF TO cl_salv_columns_table,
        lo_col  TYPE REF TO cl_salv_column_table.

  TRY.
      cl_salv_table=>factory(
        IMPORTING r_salv_table = lo_alv
        CHANGING  t_table      = gt_data ).

      lo_cols = lo_alv->get_columns( ).
      lo_cols->set_optimize( abap_true ).

      lo_alv->get_functions( )->set_all( abap_true ).

      lo_alv->display( ).

    CATCH cx_salv_msg.
      MESSAGE 'ALV Error' TYPE 'E'.
  ENDTRY.

ENDFORM.

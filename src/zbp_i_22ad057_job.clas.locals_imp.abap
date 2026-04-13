" 1. Create a Global Buffer to hold data between the Interaction and Save phases
CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    CLASS-DATA: mt_job_create TYPE STANDARD TABLE OF z22ad057_job,
                mt_job_update TYPE STANDARD TABLE OF z22ad057_job,
                mt_job_delete TYPE STANDARD TABLE OF z22ad057_job.
ENDCLASS.

" 2. The Interaction Phase
CLASS lhc_JobPortal DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR JobPortal RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE JobPortal.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE JobPortal.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE JobPortal.

    METHODS read FOR READ
      IMPORTING keys FOR READ JobPortal RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK JobPortal.
ENDCLASS.

CLASS lhc_JobPortal IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    DATA ls_db_job TYPE z22ad057_job.

    LOOP AT entities INTO DATA(ls_entity).
      " Generate unique ID
      TRY.
          ls_db_job-job_req_id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
      ENDTRY.

      " Map data
      ls_db_job-client         = sy-mandt.
      ls_db_job-title          = ls_entity-Title.
      ls_db_job-department     = ls_entity-Department.
      ls_db_job-location       = ls_entity-Location.
      ls_db_job-ai_match_score = ls_entity-AiMatchScore.
      ls_db_job-status         = ls_entity-Status.

      " Admin fields
      ls_db_job-created_by = cl_abap_context_info=>get_user_technical_name( ).
      GET TIME STAMP FIELD ls_db_job-created_at.
      ls_db_job-last_changed_by = ls_db_job-created_by.
      ls_db_job-last_changed_at = ls_db_job-created_at.

      " DO NOT INSERT TO DATABASE HERE. Add to our global buffer instead.
      APPEND ls_db_job TO lcl_buffer=>mt_job_create.

      " Return the ID to the framework
      INSERT VALUE #( %cid = ls_entity-%cid
                      JobReqId = ls_db_job-job_req_id ) INTO TABLE mapped-jobportal.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    DATA ls_db_job TYPE z22ad057_job.

    LOOP AT entities INTO DATA(ls_entity).
      SELECT SINGLE * FROM z22ad057_job WHERE job_req_id = @ls_entity-JobReqId INTO @ls_db_job.

      IF sy-subrc = 0.
        IF ls_entity-%control-Title = if_abap_behv=>mk-on.
          ls_db_job-title = ls_entity-Title.
        ENDIF.
        IF ls_entity-%control-Department = if_abap_behv=>mk-on.
          ls_db_job-department = ls_entity-Department.
        ENDIF.
        IF ls_entity-%control-Location = if_abap_behv=>mk-on.
          ls_db_job-location = ls_entity-Location.
        ENDIF.
        IF ls_entity-%control-AiMatchScore = if_abap_behv=>mk-on.
          ls_db_job-ai_match_score = ls_entity-AiMatchScore.
        ENDIF.
        IF ls_entity-%control-Status = if_abap_behv=>mk-on.
          ls_db_job-status = ls_entity-Status.
        ENDIF.

        ls_db_job-last_changed_by = cl_abap_context_info=>get_user_technical_name( ).
        GET TIME STAMP FIELD ls_db_job-last_changed_at.

        " DO NOT UPDATE DATABASE HERE. Add to our global buffer instead.
        APPEND ls_db_job TO lcl_buffer=>mt_job_update.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    DATA ls_db_job TYPE z22ad057_job.
    LOOP AT keys INTO DATA(ls_key).
      " Pass the ID to the delete buffer
      ls_db_job-job_req_id = ls_key-JobReqId.
      APPEND ls_db_job TO lcl_buffer=>mt_job_delete.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    SELECT * FROM z22ad057_job FOR ALL ENTRIES IN @keys
      WHERE job_req_id = @keys-JobReqId
      INTO TABLE @DATA(lt_job).

    LOOP AT lt_job INTO DATA(ls_job).
      INSERT VALUE #( JobReqId = ls_job-job_req_id
                      Title = ls_job-title
                      Department = ls_job-department
                      Location = ls_job-location
                      AiMatchScore = ls_job-ai_match_score
                      Status = ls_job-status ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

" 3. The Save Phase
CLASS lsc_ZI_22AD057_JOB DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_ZI_22AD057_JOB IMPLEMENTATION.
  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    " THIS is where we are allowed to write to the database!
    " We check the buffers and write the data.

    IF lcl_buffer=>mt_job_create IS NOT INITIAL.
      INSERT z22ad057_job FROM TABLE @lcl_buffer=>mt_job_create.
    ENDIF.

    IF lcl_buffer=>mt_job_update IS NOT INITIAL.
      UPDATE z22ad057_job FROM TABLE @lcl_buffer=>mt_job_update.
    ENDIF.

    IF lcl_buffer=>mt_job_delete IS NOT INITIAL.
      DELETE z22ad057_job FROM TABLE @lcl_buffer=>mt_job_delete.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup.
    " Always clear the buffers after a save or an error
    CLEAR: lcl_buffer=>mt_job_create,
           lcl_buffer=>mt_job_update,
           lcl_buffer=>mt_job_delete.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.
ENDCLASS.

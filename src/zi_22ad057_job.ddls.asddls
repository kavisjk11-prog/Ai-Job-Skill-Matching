@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Job Portal 22AD057'
define root view entity ZI_22AD057_JOB
  as select from z22ad057_job
{
  key job_req_id      as JobReqId,
  title               as Title,
  department          as Department,
  location            as Location,
  ai_match_score      as AiMatchScore,
  status              as Status,
  
  /* Administrative Fields */
  @Semantics.user.createdBy: true
  created_by          as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at          as CreatedAt,
  @Semantics.user.lastChangedBy: true
  last_changed_by     as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at     as LastChangedAt
}

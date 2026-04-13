@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for Job Portal 22AD057'
@Metadata.allowExtensions: true
define root view entity ZC_22AD057_JOB
  provider contract transactional_query
  as projection on ZI_22AD057_JOB
{
  key JobReqId,
  Title,
  Department,
  Location,
  AiMatchScore,
  Status,
  CreatedBy,
  CreatedAt,
  LastChangedBy,
  LastChangedAt
}

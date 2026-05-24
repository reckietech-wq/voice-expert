enum EnumApis {
  login('auth/login'),
  refreshToken('auth/refresh'),
  createInspection('inspection/create-inspection/'),
  getModelCheckList('checklist/1HGCM82633A123457'), //view=LEFT
  getVinIssues('inspection/all'),
  getWorkstations('workstation/all');

  final String path;
  const EnumApis(this.path);
}

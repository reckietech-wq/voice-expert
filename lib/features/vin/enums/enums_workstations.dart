enum EnumWorkstations {
  workstation1(2, 'Workstation 1'),
  workstation2(3, 'Workstation 2'),
  workstation3(4, 'Workstation 3'),
  workstation4(5, 'Workstation PDI');

  final int id;
  final String label;

  const EnumWorkstations(this.id, this.label);
}

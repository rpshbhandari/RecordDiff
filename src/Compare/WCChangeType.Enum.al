enum 80900 "WC Change Type"
{
    Extensible = false;
    Caption = 'Change Type';

    value(0; Changed) { Caption = 'Changed'; }
    value(1; Added) { Caption = 'Added'; }
    value(2; Removed) { Caption = 'Removed'; }
    value(3; "Not Compared") { Caption = 'Not Compared'; }
}

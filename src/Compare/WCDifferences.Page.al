page 80906 "WC Differences"
{
    ApplicationArea = All;
    Caption = 'RecordDiff - Differences';
    DataCaptionExpression = GetCaption();
    PageType = List;
    SourceTable = "WC Difference";
    SourceTableView = sorting("Comparison No.", "High Risk", "Table ID") order(descending);
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Differences)
            {
                field("High Risk"; Rec."High Risk")
                {
                    ToolTip = 'Specifies whether the difference can affect posting to the general ledger.';
                }
                field(ChangeField; ChangeText)
                {
                    Caption = 'Change';
                    StyleExpr = ChangeStyle;
                    ToolTip = 'Specifies what is different. For one company over time: added, removed or changed. For two environments or companies: which one has the record, or that a value is different.';
                }
                field("Change Type"; Rec."Change Type")
                {
                    ToolTip = 'Specifies the kind of difference, going from the first snapshot to the last.';
                    Visible = false;
                }
                field("Table Name"; Rec."Table Name")
                {
                    ToolTip = 'Specifies the setup table.';
                }
                field("Record Key"; Rec."Record Key")
                {
                    ToolTip = 'Specifies the record in the table.';
                }
                field("Field Name"; Rec."Field Name")
                {
                    ToolTip = 'Specifies the field that is different.';
                }
                field("Old Value"; Rec."Old Value")
                {
                    CaptionClass = '3,' + OldHeading;
                    ToolTip = 'Specifies the value in the snapshot that was taken first.';
                }
                field("New Value"; Rec."New Value")
                {
                    CaptionClass = '3,' + NewHeading;
                    ToolTip = 'Specifies the value in the snapshot that was taken last.';
                }
                field(Note; Rec.Note)
                {
                    ToolTip = 'Specifies why something was not compared.';
                }
            }
        }
    }

    views
    {
        view(HighRiskOnly)
        {
            Caption = 'High risk only';
            Filters = where("High Risk" = const(true));
        }
        view(NotCompared)
        {
            Caption = 'Not compared';
            Filters = where("Change Type" = const("Not Compared"));
        }
    }

    trigger OnOpenPage()
    var
        Comparison: Record "WC Comparison";
    begin
        OldHeading := Rec.FieldCaption("Old Value");
        NewHeading := Rec.FieldCaption("New Value");
        if not Rec.FindFirst() then
            exit;
        if Comparison.Get(Rec."Comparison No.") then begin
            OldHeading := Comparison."Old Heading";
            NewHeading := Comparison."New Heading";
            OldSource := Comparison."Old Source";
            NewSource := Comparison."New Source";
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        ChangeStyle := GetStyle();
        ChangeText := GetChangeText();
    end;

    var
        ChangeStyle: Text;
        ChangeText: Text;
        OldSource: Text;
        NewSource: Text;
        OnlyInTxt: Label 'Only in %1', Comment = '%1 = environment or company';
        DifferentTxt: Label 'Different';
        OldHeading: Text;
        NewHeading: Text;
        CaptionTxt: Label '%1 → %2', Comment = '%1 = old snapshot, %2 = new snapshot', Locked = true;

    /// <summary>Nothing was added or removed when two environments or companies simply differ.</summary>
    local procedure GetChangeText(): Text
    begin
        if OldSource = '' then
            exit(Format(Rec."Change Type"));
        case Rec."Change Type" of
            Rec."Change Type"::Added:
                exit(StrSubstNo(OnlyInTxt, NewSource));
            Rec."Change Type"::Removed:
                exit(StrSubstNo(OnlyInTxt, OldSource));
            Rec."Change Type"::Changed:
                exit(DifferentTxt);
            else
                exit(Format(Rec."Change Type"));
        end;
    end;

    local procedure GetStyle(): Text
    begin
        // Red and green would suggest that one side is wrong.
        if (OldSource <> '') and (Rec."Change Type" <> Rec."Change Type"::"Not Compared") then
            exit(Format(PageStyle::Ambiguous));
        case Rec."Change Type" of
            Rec."Change Type"::Added:
                exit(Format(PageStyle::Favorable));
            Rec."Change Type"::Removed:
                exit(Format(PageStyle::Unfavorable));
            Rec."Change Type"::Changed:
                exit(Format(PageStyle::Ambiguous));
            else
                exit(Format(PageStyle::Subordinate));
        end;
    end;

    local procedure GetCaption(): Text
    var
        Comparison: Record "WC Comparison";
    begin
        if not Comparison.Get(Rec."Comparison No.") then
            exit('');
        exit(StrSubstNo(CaptionTxt, Comparison."Old Snapshot", Comparison."New Snapshot"));
    end;
}

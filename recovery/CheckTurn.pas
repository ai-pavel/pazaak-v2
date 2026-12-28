program CheckTurn;
{$mode delphi}{$C+}
uses RecoveredTurn, SysUtils;
type
  TTest = class(TRecoveredTurn)
    Turns, Ends, Starts, Cards: Integer;
    Enabled: Boolean;
    procedure SetInput(Value: Boolean); override;
    procedure GrayLabel(const Name: string); override;
    procedure ResolveSet; override;
    procedure OpponentTurn; override;
    procedure BeginTurn(Side: TSide); override;
    procedure PlayCard(Side: TSide; Index: TCardIndex); override;
  end;
procedure TTest.SetInput(Value: Boolean); begin Enabled := Value end;
procedure TTest.GrayLabel(const Name: string); begin Assert(Name='lbl_sum0') end;
procedure TTest.ResolveSet; begin Inc(Ends) end;
procedure TTest.OpponentTurn; begin Inc(Turns); if Turns=3 then Passed[1]:=True end;
procedure TTest.BeginTurn(Side: TSide); begin Assert(Side=0); Inc(Starts) end;
procedure TTest.PlayCard(Side: TSide; Index: TCardIndex);
begin Assert((Side=0) and (Index=4)); Inc(Cards) end;
begin
  with TTest.Create do try
    Score[0]:=21; btn_endClick(nil);
    Assert((Ends=1) and (Turns=0) and Enabled);
    Score[0]:=20; btn_endClick(nil);
    Assert((Starts=1) and (Turns=1));
    btn_pasClick(nil);
    Assert(Passed[0] and (Turns=3) and (Ends=2) and Enabled);
    btn_endClick(nil); Assert((Ends=3) and (Turns=3));
    img_crd_pl0DblClick(4); Assert(Cards=0);
  finally Free end;
  with TTest.Create do try
    Score[1]:=22; btn_endClick(nil); Assert((Ends=1) and (Starts=0));
    Count[0]:=9; img_crd_pl0DblClick(4);
    Count[0]:=8; CardPlayed[0]:=True; img_crd_pl0DblClick(4);
    Assert(Cards=0);
    CardPlayed[0]:=False; img_crd_pl0DblClick(4); Assert(Cards=1);
    try img_crd_pl0DblClick(24); Assert(False) except on ERangeError do ; end;
  finally Free end;
  WriteLn('OK');
end.

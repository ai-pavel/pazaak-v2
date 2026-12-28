unit RecoveredTurn;
{$mode delphi}
interface
type
  TSide = 0..1;
  TCardIndex = 1..23;
  { Adapted from TFormMain. Field names inferred, original offsets in hex. }
  TRecoveredTurn = class
    Count: array[TSide] of ShortInt;       // $69B
    Score: array[TSide] of ShortInt;       // $69D
    CardPlayed: array[TSide] of Boolean;  // $6A1
    Passed: array[TSide] of Boolean;      // $6A3
    procedure SetInput(Value: Boolean); virtual; abstract;
    procedure GrayLabel(const Name: string); virtual; abstract;
    procedure ResolveSet; virtual; abstract; // $477EA8
    procedure OpponentTurn; virtual; abstract; // $4796A8
    procedure BeginTurn(Side: TSide); virtual; abstract; // $4787F4
    procedure PlayCard(Side: TSide; Index: TCardIndex); virtual; abstract; // $478E18
    procedure Stand(Side: TSide);
    procedure btn_endClick(Sender: TObject);
    procedure btn_pasClick(Sender: TObject);
    procedure img_crd_pl0DblClick(Tag: Integer);
  end;
implementation
uses SysUtils;

procedure TRecoveredTurn.Stand(Side: TSide); // $47ABB4
begin
  Passed[Side] := True;
  GrayLabel('lbl_sum' + IntToStr(Side));
end;

procedure TRecoveredTurn.btn_endClick(Sender: TObject); // $479608
begin
  SetInput(False);
  if (Passed[0] and Passed[1]) or (Score[0] > 20) then
    ResolveSet
  else begin
    OpponentTurn;
    if (Passed[0] and Passed[1]) or (Score[1] > 20) then
      ResolveSet
    else if Passed[0] then
      btn_endClick(nil)
    else
      BeginTurn(0);
  end;
  SetInput(True);
end;

procedure TRecoveredTurn.btn_pasClick(Sender: TObject); // $479690
begin
  Stand(0);
  btn_endClick(nil);
end;

procedure TRecoveredTurn.img_crd_pl0DblClick(Tag: Integer); // $4787C0
begin
  if (Count[0] = 9) or Passed[0] or CardPlayed[0] then Exit;
  if (Tag < 1) or (Tag > 23) then raise ERangeError.Create('Card tag');
  PlayCard(0, Tag);
end;
end.

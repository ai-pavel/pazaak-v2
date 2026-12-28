object FormStat: TFormStat
  Left = 500
  Top = 120
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Пазааk. Рейтинг и статисктиа'
  ClientHeight = 460
  ClientWidth = 500
  Color = 14215660
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clNavy
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = [fsBold]
  OldCreateOrder = False
  Position = poMainFormCenter
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object img_bg_Stat: TImage
    Left = 0
    Top = 0
    Width = 500
    Height = 460
    Transparent = True
  end
  object PageControl: TPageControl
    Left = 61
    Top = 56
    Width = 380
    Height = 358
    ActivePage = ts_Stt
    TabIndex = 1
    TabOrder = 0
    OnChange = PageControlChange
    object ts_Rtg: TTabSheet
      Caption = 'Общий рейтинг'
      object lb_Rtg: TListBox
        Left = 81
        Top = 37
        Width = 210
        Height = 256
        Style = lbOwnerDrawFixed
        BorderStyle = bsNone
        Color = 14215660
        Enabled = False
        ItemHeight = 16
        Items.Strings = ('02 - Qwerty Asdfgh' '03 - Qwerty Asdfgh' '04 - Qwerty Asdfgh' '05 - Qwerty Asdfgh' '06 - Qwerty Asdfgh' '07 - Qwerty Asdfgh' '08 - Qwerty Asdfgh' '09 - Qwerty Asdfgh' '10 - Qwerty Asdfgh' '11 - Qwerty Asdfgh' '12 - Qwerty Asdfgh' '13 - Qwerty Asdfgh' '14 - Qwerty Asdfgh' '15 - Qwerty Asdfgh' '16 - Qwerty Asdfgh' 'WWWWWWWWWWWWWWWWMMM')
        Sorted = True
        TabOrder = 0
        OnDrawItem = lb_RtgDrawItem
      end
    end
    object ts_Stt: TTabSheet
      Caption = 'Статистика игрока'
      ImageIndex = 1
      object gb_Party: TGroupBox
        Left = 17
        Top = 16
        Width = 337
        Height = 89
        Caption = 'Партии'
        TabOrder = 0
        object lbl_pw_h: TLabel
          Left = 25
          Top = 53
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Из них выиграно: 0 (100%)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
        end
        object lbl_pt_h: TLabel
          Left = 25
          Top = 29
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Всего сыграно: 0'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
        end
        object lbl_pt_t: TLabel
          Left = 24
          Top = 28
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Всего сыграно: 0'
          Transparent = True
        end
        object lbl_pw_t: TLabel
          Left = 24
          Top = 52
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Из них выиграно: 0 (100%)'
          Transparent = True
        end
      end
      object gb_Kubok: TGroupBox
        Left = 17
        Top = 120
        Width = 337
        Height = 89
        Caption = 'Кубки'
        TabOrder = 1
        object lbl_kt_h: TLabel
          Left = 25
          Top = 29
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Всего сыграно: 0'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
        end
        object lbl_kw_h: TLabel
          Left = 25
          Top = 53
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Из них выигрыно: 0 (100%)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
        end
        object lbl_kt_t: TLabel
          Left = 24
          Top = 28
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Всего сыграно: 0'
          Transparent = True
        end
        object lbl_kw_t: TLabel
          Left = 24
          Top = 52
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Из них выигрыно: 0 (100%)'
          Transparent = True
        end
      end
      object gb_Chemp: TGroupBox
        Left = 17
        Top = 224
        Width = 337
        Height = 89
        Caption = 'Чемпионаты'
        TabOrder = 2
        object lbl_ct_h: TLabel
          Left = 25
          Top = 29
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Всего сыграно: 0'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
        end
        object lbl_cs_h: TLabel
          Left = 25
          Top = 53
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Рейтинг: 0'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clSilver
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
        end
        object lbl_ct_t: TLabel
          Left = 24
          Top = 28
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Всего сыграно: 0'
          Transparent = True
        end
        object lbl_cs_t: TLabel
          Left = 24
          Top = 52
          Width = 300
          Height = 13
          AutoSize = False
          Caption = 'Рейтинг: 0'
          Transparent = True
        end
      end
    end
  end
end

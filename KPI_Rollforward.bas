Attribute VB_Name = "KPI_Rollforward"
Option Explicit
'==========================================================================
' 월별 배송데이터 -> KPI 파일 자동 작성 매크로
'  - 사용법: KPI 통합문서(전월 파일)를 연 상태에서 Run_Monthly_KPI 실행
'            -> 월별 배송데이터 파일(시트명 yymmdd) 선택 -> 자동 작성
'  - 반드시 전월 KPI 파일의 "복사본"에서 먼저 실행해 보세요. (실행 전 자동 백업 파일도 생성)
'==========================================================================

Private gKnownCity As Object   ' 도 생략 시/군 -> 시도 (예: 평택시 -> 경기)
Private gKnownArea As Object   ' 기존 지역합 목록
Private gAreaMap As Object     ' 지역합 -> "권역|대권역"
Private gAsked As Object       ' 신규 지역(사용자 입력) -> "권역|대권역"

'--------------------------------------------------------------------------
' 공통 유틸
'--------------------------------------------------------------------------
Private Function NB() As String
    NB = ChrW(160)
End Function

Private Function IsWs(ByVal ch As String) As Boolean
    IsWs = (ch = " " Or ch = NB() Or ch = vbTab Or ch = vbCr Or ch = vbLf)
End Function

Private Function TrimAll(ByVal s As String) As String
    Dim a As Long, b As Long
    a = 1: b = Len(s)
    Do While a <= b
        If IsWs(Mid$(s, a, 1)) Then a = a + 1 Else Exit Do
    Loop
    Do While b >= a
        If IsWs(Mid$(s, b, 1)) Then b = b - 1 Else Exit Do
    Loop
    TrimAll = Mid$(s, a, b - a + 1)
End Function

Private Function LTrimSp(ByVal s As String) As String
    Do While Len(s) > 0
        If Left$(s, 1) = " " Or Left$(s, 1) = NB() Then s = Mid$(s, 2) Else Exit Do
    Loop
    LTrimSp = s
End Function

Private Function FirstTok(ByVal s As String) As String
    Dim i As Long, ch As String
    For i = 1 To Len(s)
        ch = Mid$(s, i, 1)
        If ch = " " Or ch = NB() Then FirstTok = Left$(s, i - 1): Exit Function
    Next i
    FirstTok = s
End Function

Private Function Cs(ByVal v As Variant) As String
    If IsError(v) Then
        Cs = ""
    ElseIf IsNull(v) Or IsEmpty(v) Then
        Cs = ""
    Else
        Cs = TrimAll(CStr(v))
    End If
End Function

Private Function ColL(ByVal c As Long) As String
    ColL = Split(Cells(1, c).Address(True, False), "$")(0)
End Function

Private Function LastRowOf(ws As Worksheet, ByVal col As Long) As Long
    LastRowOf = ws.Cells(ws.Rows.Count, col).End(xlUp).Row
End Function

Private Function FindRow(ws As Worksheet, ByVal col As Long, ByVal txt As String, ByVal startRow As Long) As Long
    Dim r As Long, lastR As Long
    lastR = LastRowOf(ws, col)
    For r = startRow To lastR
        If Cs(ws.Cells(r, col).Value) = txt Then FindRow = r: Exit Function
    Next r
    FindRow = 0
End Function

Private Function SheetExists(wb As Workbook, ByVal nm As String) As Boolean
    Dim ws As Worksheet
    For Each ws In wb.Worksheets
        If ws.Name = nm Then SheetExists = True: Exit Function
    Next ws
End Function

Private Sub QuickSortStr(a() As String, ByVal lo As Long, ByVal hi As Long)
    Dim i As Long, j As Long, p As String, t As String
    i = lo: j = hi
    p = a((lo + hi) \ 2)
    Do While i <= j
        Do While StrComp(a(i), p, vbBinaryCompare) < 0: i = i + 1: Loop
        Do While StrComp(a(j), p, vbBinaryCompare) > 0: j = j - 1: Loop
        If i <= j Then
            t = a(i): a(i) = a(j): a(j) = t
            i = i + 1: j = j - 1
        End If
    Loop
    If lo < j Then QuickSortStr a, lo, j
    If i < hi Then QuickSortStr a, i, hi
End Sub

'--------------------------------------------------------------------------
' 주소 정리 / 권역 분류
'--------------------------------------------------------------------------
Private Function ProvPairs() As Variant
    ProvPairs = Array("경기도", "경기", "경상북도", "경북", "경상남도", "경남", "충청북도", "충북", _
        "충청남도", "충남", "전라북도", "전북", "전라남도", "전남", "강원특별자치도", "강원", "강원도", "강원", _
        "제주특별자치도", "제주", "제주도", "제주", "서울특별시", "서울", "서울시", "서울", _
        "부산광역시", "부산", "부산시", "부산", "대구광역시", "대구", "인천광역시", "인천", _
        "광주광역시", "광주", "대전광역시", "대전", "울산광역시", "울산", "세종특별자치시", "세종", "세종시", "세종", _
        "대전시", "대전", "대구시", "대구", "인천시", "인천", "울산시", "울산", "전남광주", "광주")
End Function

Private Function NormAddr(ByVal addr As String) As String
    Dim s As String, tok As String, pp As Variant, i As Long
    Dim p As String, rest As String, t As String
    s = TrimAll(addr)
    ' 광주시 광산구/북구... = 광주광역시 (경기 광주시 아님)
    If Left$(s, 3) = "광주시" Then
        rest = LTrimSp(Mid$(s, 4))
        Select Case FirstTok(rest)
            Case "광산구", "북구", "서구", "동구", "남구": s = "광주 " & rest
        End Select
    End If
    tok = FirstTok(s)
    If gKnownCity.Exists(tok) Then s = gKnownCity(tok) & s
    pp = ProvPairs()
    For i = 0 To UBound(pp) Step 2
        If Left$(s, Len(pp(i))) = pp(i) Then
            s = pp(i + 1) & LTrimSp(Mid$(s, Len(pp(i)) + 1))
            Exit For
        End If
    Next i
    p = Left$(s, 2)
    rest = LTrimSp(Mid$(s, 3))
    t = FirstTok(rest)
    If gKnownArea.Exists(p & t & "시") Then
        If Right$(t, 1) <> "시" And Right$(t, 1) <> "군" Then s = p & t & "시" & Mid$(rest, Len(t) + 1)
    End If
    NormAddr = Replace(s, " ", "")
End Function

Private Function Juso(ByVal g As String) As String
    Dim h As String
    h = Left$(g, 2)
    Select Case h
        Case "서울", "인천", "대전", "대구", "부산", "광주", "울산", "세종", "제주"
            Juso = h
        Case Else
            Juso = h & Mid$(g, 3, 3)
    End Select
End Function

Private Function DaeOf(ByVal kw As String) As String
    If kw = "수도권" Then
        DaeOf = "수도권"
    ElseIf kw = "제주권" Then
        DaeOf = "제주권"
    ElseIf kw = "" Then
        DaeOf = ""
    Else
        DaeOf = "지방권"
    End If
End Function

Private Sub BuildMaps(wb As Workbook)
    Dim ws As Worksheet, v As Variant, i As Long, n As Long, kk As Variant, t As String
    Set gKnownCity = CreateObject("Scripting.Dictionary")
    Set gKnownArea = CreateObject("Scripting.Dictionary")
    Set gAreaMap = CreateObject("Scripting.Dictionary")
    Set gAsked = CreateObject("Scripting.Dictionary")

    Set ws = wb.Worksheets("배송지역방문일")
    n = LastRowOf(ws, 4)
    If n >= 2 Then
        v = ws.Range("D2:F" & n).Value
        For i = 1 To UBound(v, 1)
            If Cs(v(i, 1)) <> "" Then gAreaMap(Cs(v(i, 1))) = Cs(v(i, 2)) & "|" & Cs(v(i, 3))
        Next i
    End If
    Set ws = wb.Worksheets("마스터")
    n = LastRowOf(ws, 1)
    If n >= 2 Then
        v = ws.Range("A2:I" & n).Value
        For i = 1 To UBound(v, 1)
            If Cs(v(i, 7)) <> "" And Cs(v(i, 6)) <> "" Then gAreaMap(Cs(v(i, 7))) = Cs(v(i, 6)) & "|" & Cs(v(i, 5))
        Next i
    End If
    For Each kk In gAreaMap.Keys
        gKnownArea(CStr(kk)) = 1
        t = Mid$(CStr(kk), 3)
        If (Len(CStr(kk)) >= 4 And Right$(t, 1) = "시") Or Right$(t, 1) = "군" Then
            If Not gKnownCity.Exists(t) Then gKnownCity(t) = Left$(CStr(kk), 2)
        End If
    Next kk
End Sub

Private Sub Classify(ByVal L As String, ByRef kw As String, ByRef dae As String)
    Dim a As Variant, q As String
    If gAreaMap.Exists(L) Then
        a = Split(gAreaMap(L), "|"): kw = a(0): dae = a(1)
    ElseIf gAsked.Exists(L) Then
        a = Split(gAsked(L), "|"): kw = a(0): dae = a(1)
    Else
        q = TrimAll(InputBox("새로운 지역 [" & L & "] 의 권역을 입력하세요." & vbCrLf & _
            "(수도권/충북권/충남권/경북권/경남권/전북권/전남권/강원권/제주권)", "신규 지역", "수도권"))
        kw = q: dae = DaeOf(q)
        gAsked(L) = kw & "|" & dae
    End If
End Sub

'--------------------------------------------------------------------------
' 메인
'--------------------------------------------------------------------------
Public Sub Run_Monthly_KPI()
    Dim wb As Workbook, src As Workbook, fn As Variant
    Dim nm As Variant
    Set wb = ActiveWorkbook
    For Each nm In Array("Issue", "종합", "마스터", "지방지역 방문일", "월별 배송지역 방문영업일", "배송지역방문일", "지방 지역별 배송건수", "피벗")
        If Not SheetExists(wb, CStr(nm)) Then
            MsgBox "이 통합문서에 [" & nm & "] 시트가 없습니다. 전월 KPI 파일을 연 상태에서 실행하세요.", vbCritical
            Exit Sub
        End If
    Next nm

    fn = Application.GetOpenFilename("Excel 파일 (*.xlsx;*.xlsm;*.xls),*.xlsx;*.xlsm;*.xls", , "월별 배송데이터 파일 선택")
    If VarType(fn) = vbBoolean Then Exit Sub
    If MsgBox("[" & wb.Name & "] 에 선택한 월 데이터를 반영합니다." & vbCrLf & _
              "전월 KPI 파일의 복사본에서 실행하는 것을 권장합니다. 계속할까요?", vbYesNo + vbQuestion) <> vbYes Then Exit Sub

    ' 백업
    On Error Resume Next
    If wb.Path <> "" Then
        wb.SaveCopyAs wb.Path & Application.PathSeparator & "백업_" & Format(Now, "yyyymmdd_hhnnss") & "_" & wb.Name
    End If
    On Error GoTo 0

    Dim calcMode As Long, cancelled As Boolean
    calcMode = Application.Calculation
    Application.ScreenUpdating = False
    Application.Calculation = xlCalculationManual
    Application.EnableEvents = False

    On Error GoTo EH
    Set src = Workbooks.Open(CStr(fn), ReadOnly:=True, UpdateLinks:=0)

    ' ---- 1) 일자별 시트 읽기
    Dim shNames() As String, nn As Long, sh As Worksheet, i As Long, j As Long, tmp As String
    ReDim shNames(1 To src.Worksheets.Count)
    For Each sh In src.Worksheets
        If Len(sh.Name) = 6 And IsNumeric(sh.Name) Then nn = nn + 1: shNames(nn) = sh.Name
    Next sh
    If nn = 0 Then Err.Raise vbObjectError + 1, , "일자별 시트(예: 261102)를 찾을 수 없습니다."
    For i = 1 To nn - 1
        For j = i + 1 To nn
            If StrComp(shNames(i), shNames(j), vbBinaryCompare) > 0 Then tmp = shNames(i): shNames(i) = shNames(j): shNames(j) = tmp
        Next j
    Next i

    Dim totRows As Long, lr As Long
    For i = 1 To nn
        lr = LastRowOf(src.Worksheets(shNames(i)), 1)
        If lr >= 2 Then totRows = totRows + lr - 1
    Next i

    BuildMaps wb
    FreezePrevMonth wb

    Dim raw() As Variant, rc As Long, v As Variant, r As Long
    Dim dRaw() As Date, kwA() As String, daeA() As String, LA() As String, gA() As String
    ReDim raw(1 To totRows, 1 To 15)
    ReDim dRaw(1 To totRows): ReDim kwA(1 To totRows): ReDim daeA(1 To totRows): ReDim LA(1 To totRows): ReDim gA(1 To totRows)
    Dim skipped As Long, g As String, aL As String, kw As String, dae As String
    For i = 1 To nn
        Set sh = src.Worksheets(shNames(i))
        lr = LastRowOf(sh, 1)
        If lr >= 2 Then
            v = sh.Range("A2:I" & lr).Value
            For r = 1 To UBound(v, 1)
                If IsDate(v(r, 1)) And Cs(v(r, 3)) <> "" Then
                    rc = rc + 1
                    g = NormAddr(Cs(v(r, 6)))
                    aL = Juso(g)
                    Classify aL, kw, dae
                    ' 고객사별 예외: 용마로지스 안성센터 = 제주 제주시 (제주권)
                    If InStr(Replace(Cs(v(r, 4)), " ", ""), "용마로지스안성센터") > 0 Then
                        g = "제주제주시": aL = "제주": kw = "제주권": dae = "제주권"
                    End If
                    dRaw(rc) = CDate(v(r, 1)): kwA(rc) = kw: daeA(rc) = dae: LA(rc) = aL: gA(rc) = g
                    raw(rc, 1) = CDate(v(r, 1))
                    raw(rc, 2) = Cs(v(r, 2))
                    raw(rc, 3) = Cs(v(r, 3))
                    raw(rc, 4) = CStr(v(r, 4))
                    raw(rc, 5) = CStr(v(r, 5))
                    raw(rc, 6) = CStr(v(r, 6))
                    raw(rc, 7) = g
                    raw(rc, 8) = "=LEFT(G" & rc + 1 & ",2)"
                    raw(rc, 9) = "=MID(G" & rc + 1 & ",3,3)"
                    raw(rc, 10) = dae
                    raw(rc, 11) = kw
                    If aL = Left$(g, 2) Then raw(rc, 12) = "=H" & rc + 1 Else raw(rc, 12) = "=H" & rc + 1 & "&I" & rc + 1
                    raw(rc, 13) = CStr(v(r, 7))
                    raw(rc, 14) = CStr(v(r, 8))
                    raw(rc, 15) = CStr(v(r, 9))
                ElseIf Not IsEmpty(v(r, 1)) Or Cs(v(r, 3)) <> "" Then
                    skipped = skipped + 1
                End If
            Next r
        End If
    Next i
    src.Close SaveChanges:=False
    Set src = Nothing
    If rc = 0 Then Err.Raise vbObjectError + 2, , "읽어온 데이터가 없습니다."

    Dim yy As Long, mm As Long, dMin As Date, dMax As Date
    dMin = dRaw(1): dMax = dRaw(1)
    For i = 2 To rc
        If dRaw(i) < dMin Then dMin = dRaw(i)
        If dRaw(i) > dMax Then dMax = dRaw(i)
    Next i
    yy = Year(dMin): mm = Month(dMin)
    If Year(dMax) <> yy Or Month(dMax) <> mm Then
        If MsgBox("데이터가 두 달 이상에 걸쳐 있습니다 (" & Format(dMin, "yyyy-mm-dd") & " ~ " & Format(dMax, "yyyy-mm-dd") & ")." & vbCrLf & _
                  "시작일 기준 " & mm & "월로 계속할까요?", vbYesNo + vbExclamation) <> vbYes Then cancelled = True: GoTo Done
    End If

    ' ---- 2) 중복 제거(고객/주소 단위) + 정렬 -> 마스터 행
    Dim dict As Object, key As String, nm2 As Long
    Set dict = CreateObject("Scripting.Dictionary")
    Dim idx() As Long, sk() As String
    ReDim idx(1 To rc)
    For i = 1 To rc
        key = CStr(CLng(dRaw(i))) & Chr(1) & raw(i, 2) & Chr(1) & raw(i, 3) & Chr(1) & raw(i, 4) & Chr(1) & gA(i)
        If Not dict.Exists(key) Then
            dict(key) = 1
            nm2 = nm2 + 1: idx(nm2) = i
        End If
    Next i
    ReDim sk(1 To nm2)
    For i = 1 To nm2
        j = idx(i)
        sk(i) = Format(dRaw(j), "yyyymmdd") & Chr(1) & raw(j, 2) & Chr(1) & raw(j, 3) & Chr(1) & LCase$(CStr(raw(j, 4))) & Chr(1) & _
                daeA(j) & Chr(1) & kwA(j) & Chr(1) & LA(j) & Chr(1) & gA(j) & Chr(2) & Format(j, "000000")
    Next i
    If nm2 > 1 Then QuickSortStr sk, 1, nm2
    Dim mast() As Variant, k2 As Long
    ReDim mast(1 To nm2, 1 To 9)
    For i = 1 To nm2
        j = CLng(Mid$(sk(i), InStrRev(sk(i), Chr(2)) + 1))
        mast(i, 1) = dRaw(j): mast(i, 2) = raw(j, 2): mast(i, 3) = raw(j, 3): mast(i, 4) = raw(j, 4)
        mast(i, 5) = daeA(j): mast(i, 6) = kwA(j): mast(i, 7) = LA(j): mast(i, 8) = gA(j)
    Next i

    ' ---- 3) 원본 시트 교체
    Dim wsRaw As Worksheet, ws As Worksheet, newName As String, lastDay As Long
    lastDay = Day(DateSerial(yy, mm + 1, 0))
    newName = Right$(CStr(yy), 2) & "." & Format(mm, "00") & ".01~" & Format(mm, "00") & "." & Format(lastDay, "00")
    For Each ws In wb.Worksheets
        If ws.Name Like "##.##.##~##.##" Then Set wsRaw = ws: Exit For
    Next ws
    If wsRaw Is Nothing Then
        Set wsRaw = wb.Worksheets.Add(After:=wb.Worksheets(wb.Worksheets.Count))
        Dim hd As Variant
        hd = Array("배차일", " ", "구분", "고객사명(KR)", "담당자", "주소(Description)", "주소정리", "지역", "구", "대권역", "권역", "주소합", "연락처", "송장자료", "비고")
        For i = 0 To 14: wsRaw.Cells(1, i + 1).Value = hd(i): Next i
    End If
    If wsRaw.Name <> newName Then
        If SheetExists(wb, newName) Then Err.Raise vbObjectError + 3, , "이미 [" & newName & "] 시트가 있습니다."
        wsRaw.Name = newName
    End If
    If wsRaw.AutoFilterMode Then wsRaw.AutoFilterMode = False
    lr = LastRowOf(wsRaw, 1)
    If lr >= 2 Then wsRaw.Range("A2:O" & lr).ClearContents
    wsRaw.Range("B2:G" & rc + 1).NumberFormat = "@"
    wsRaw.Range("M2:O" & rc + 1).NumberFormat = "@"
    wsRaw.Range("H2:L" & rc + 1).NumberFormat = "General"
    wsRaw.Range("A2:O" & rc + 1).Formula = raw
    wsRaw.Range("A2:A" & rc + 1).NumberFormat = "yyyy-mm-dd"
    wsRaw.Range("A1:O" & rc + 1).AutoFilter

    ' ---- 4) 마스터 교체 (기존 마지막 행 기억 -> 수식 범위 교체)
    Dim wsM As Worksheet, oldLast As Long, newLast As Long
    Set wsM = wb.Worksheets("마스터")
    oldLast = LastRowOf(wsM, 1)
    newLast = nm2 + 1
    If wsM.AutoFilterMode Then wsM.AutoFilterMode = False
    If oldLast >= 2 Then wsM.Range("A2:I" & oldLast).ClearContents
    wsM.Range("A2:I" & newLast).Value = mast
    wsM.Range("A2:A" & newLast).NumberFormat = "yyyy-mm-dd"
    wsM.Range("A1:I" & newLast).AutoFilter

    ' ---- 5) 피벗 시트
    Dim wsP As Worksheet
    Set wsP = wb.Worksheets("피벗")
    If wsP.PivotTables.Count > 0 Then
        Dim pt As PivotTable, pc As PivotCache
        On Error Resume Next
        Set pt = wsP.PivotTables(1)
        Set pc = wb.PivotCaches.Create(SourceType:=xlDatabase, SourceData:="'" & newName & "'!R1C1:R" & rc + 1 & "C15")
        pt.ChangePivotCache pc
        pt.RefreshTable
        On Error GoTo EH
    Else
        Dim pl As Long, pv() As Variant, prevF(1 To 8) As String, curF(1 To 8) As String, diff As Boolean, kf As Long
        pl = LastRowOf(wsP, 8)
        If pl >= 4 Then wsP.Range("A4:H" & pl).ClearContents
        ReDim pv(1 To nm2, 1 To 8)
        For i = 1 To nm2
            For kf = 1 To 8: curF(kf) = CStr(mast(i, kf)): Next kf
            diff = False
            For kf = 1 To 8
                If i = 1 Or curF(kf) <> prevF(kf) Then diff = True
                If diff Then pv(i, kf) = mast(i, kf)
            Next kf
            For kf = 1 To 8: prevF(kf) = curF(kf): Next kf
        Next i
        wsP.Range("A4:H" & nm2 + 3).Value = pv
        wsP.Range("A4:A" & nm2 + 3).NumberFormat = "yyyy-mm-dd"
    End If

    ' ---- 6) 종합 / 지방 지역별 배송건수 : 마스터 참조 범위 교체
    Dim wsZ As Worksheet, wsG As Worksheet
    Set wsZ = wb.Worksheets("종합")
    Set wsG = wb.Worksheets("지방 지역별 배송건수")
    FixMasterRefs wsZ, oldLast, newLast
    FixMasterRefs wsG, oldLast, newLast

    ' ---- 7) 일자 목록
    Dim dl() As String, nd As Long, dd() As Date, tmpd As Date
    Set dict = CreateObject("Scripting.Dictionary")
    For i = 1 To nm2
        key = Format(mast(i, 1), "yyyymmdd")
        If Not dict.Exists(key) Then dict(key) = CLng(mast(i, 1))
    Next i
    nd = dict.Count
    ReDim dd(1 To nd)
    ReDim dl(1 To nd)
    i = 0
    Dim kk As Variant
    For Each kk In dict.Keys: i = i + 1: dl(i) = CStr(kk): Next kk
    QuickSortStr dl, 1, nd
    For i = 1 To nd: dd(i) = CDate(dict(dl(i))): Next i

    UpdateSummarySheet wsZ, wb, dd, nd, newLast

    ' ---- 8) 방문일 이력 시트에 추가
    Dim wsH As Worksheet, wsMo As Worksheet, hLast As Long, mLast As Long, hNew As Long, mNew As Long
    Set wsH = wb.Worksheets("배송지역방문일")
    Set wsMo = wb.Worksheets("월별 배송지역 방문영업일")
    hLast = LastRowOf(wsH, 3): mLast = LastRowOf(wsMo, 3)
    hNew = AppendVisits(wsH, hLast, mast, nm2, yy, mm, True)
    mNew = AppendVisits(wsMo, mLast, mast, nm2, yy, mm, False)

    UpdateVisitSheet wb.Worksheets("지방지역 방문일"), yy, mm, nd, hLast, hNew, mLast, mNew
    UpdateCountSheet wsG, yy, mm, newLast
    UpdateIssue wb, mm

Done:
    Application.Calculation = calcMode
    If cancelled Then
        Application.EnableEvents = True
        Application.ScreenUpdating = True
        Exit Sub
    End If
    Application.Calculate
    Application.EnableEvents = True
    Application.ScreenUpdating = True
    wb.Worksheets("Issue").Activate

    Dim msg As String, cntB As Long, cntH As Long
    For i = 1 To nm2
        If mast(i, 3) = "배송" Then cntB = cntB + 1 Else cntH = cntH + 1
    Next i
    msg = yy & "년 " & mm & "월 작성 완료" & vbCrLf & vbCrLf & _
          "- 로우 " & rc & "행 -> 마스터 " & nm2 & "건 (배송 " & cntB & " / 회수 " & cntH & ")" & vbCrLf & _
          "- 배송일수 " & nd & "일" & vbCrLf
    If gAsked.Count > 0 Then msg = msg & "- 신규 지역(직접 입력): " & Join(gAsked.Keys, ", ") & vbCrLf & _
        "  (종합 매트릭스 / 지방 지역별 배송건수 목록에 지역 행 추가 필요)" & vbCrLf
    If skipped > 0 Then msg = msg & "- 날짜/구분 누락으로 제외된 행: " & skipped & vbCrLf
    msg = msg & vbCrLf & "[직접 입력 필요] 종합 시트의 운행거리 / 주유량 / 주유금액 / 통행료 / 주차비 / 연비" & vbCrLf & _
        "[확인] Issue 시트의 FY 비교 블록과 차트, 12개월 합계 열"
    MsgBox msg, vbInformation
    Exit Sub

EH:
    Dim em As String
    em = Err.Description
    On Error Resume Next
    If Not src Is Nothing Then src.Close SaveChanges:=False
    Application.Calculation = calcMode
    Application.EnableEvents = True
    Application.ScreenUpdating = True
    MsgBox "오류로 중단되었습니다: " & em & vbCrLf & "백업_ 파일로 복구하세요.", vbCritical
End Sub

'--------------------------------------------------------------------------
' 수식 안의 마스터 참조 범위(끝 행) 교체
'--------------------------------------------------------------------------
Private Sub FixMasterRefs(ws As Worksheet, ByVal oldLast As Long, ByVal newLast As Long)
    Dim rng As Range, c As Range, f As String, nf As String, col As Variant
    If oldLast = newLast Then Exit Sub
    On Error Resume Next
    Set rng = ws.UsedRange.SpecialCells(xlCellTypeFormulas)
    On Error GoTo 0
    If rng Is Nothing Then Exit Sub
    For Each c In rng.Cells
        f = c.Formula
        If InStr(f, "마스터!") > 0 Then
            nf = f
            For Each col In Array("A", "B", "C", "D", "E", "F", "G", "H", "I")
                nf = Replace(nf, "$" & col & "$" & oldLast, "$" & col & "$" & newLast)
            Next col
            If nf <> f Then c.Formula = nf
        End If
    Next c
End Sub

'--------------------------------------------------------------------------
' 종합 시트: 일자별 / 기사별 / 지역x일자 표를 영업일수에 맞춤
'--------------------------------------------------------------------------
Private Function AdjustRows(ws As Worksheet, ByVal data1 As Long, ByVal tot As Long, ByVal nNew As Long, _
                            ByVal c1 As Long, ByVal c2 As Long, dd() As Date) As Long
    Dim nOld As Long, i As Long, c As Long
    nOld = tot - data1
    If nNew > nOld Then
        ws.Rows(tot).Resize(nNew - nOld).Insert Shift:=xlDown
    ElseIf nNew < nOld Then
        ws.Rows(data1 + nNew).Resize(nOld - nNew).Delete
    End If
    tot = data1 + nNew
    ws.Range(ws.Cells(data1, c1), ws.Cells(data1, c2)).Copy ws.Range(ws.Cells(data1, c1), ws.Cells(tot - 1, c2))
    Application.CutCopyMode = False
    For i = 1 To nNew
        ws.Cells(data1 + i - 1, 2).Value = dd(i)
    Next i
    For c = c1 + 0 To c2
        If c >= 3 Then
            If ws.Cells(tot, c).HasFormula Then
                ws.Cells(tot, c).Formula = "=SUM(" & ColL(c) & data1 & ":" & ColL(c) & (tot - 1) & ")"
            End If
        End If
    Next c
    AdjustRows = tot
End Function

Private Sub UpdateSummarySheet(ws As Worksheet, wb As Workbook, dd() As Date, ByVal nd As Long, ByVal newLast As Long)
    Dim hdr2 As Long, data2 As Long, tot2 As Long, hdr3 As Long, data3 As Long, tot3 As Long
    Dim r As Long, c As Long, i As Long, f As String

    ' (2) 일자별 배송현황
    hdr2 = FindRow(ws, 2, "배차일", 10)
    If hdr2 = 0 Then Err.Raise vbObjectError + 10, , "종합: 일자별 표를 찾을 수 없습니다."
    data2 = hdr2 + 2
    tot2 = FindRow(ws, 2, "합계", data2)
    tot2 = AdjustRows(ws, data2, tot2, nd, 2, 14, dd)
    On Error Resume Next
    wb.Names("배송").RefersTo = "=종합!$F$" & data2 & ":$G$" & (data2 + nd - 1)
    On Error GoTo 0
    ' 보조 일자 목록 (AI열)
    If IsDate(ws.Cells(hdr2, 35).Value) Then
        ws.Range(ws.Cells(hdr2, 35), ws.Cells(hdr2 + 60, 35)).ClearContents
        For i = 1 To nd: ws.Cells(hdr2 + i - 1, 35).Value = dd(i): Next i
    End If

    ' (3) 배송기사별 배송현황
    hdr3 = FindRow(ws, 2, "배차일", tot2 + 1)
    If hdr3 = 0 Then Err.Raise vbObjectError + 11, , "종합: 기사별 표를 찾을 수 없습니다."
    data3 = hdr3 + 2
    tot3 = FindRow(ws, 2, "합계", data3)
    tot3 = AdjustRows(ws, data3, tot3, nd, 2, 11, dd)
    ' 운행거리 행: 수기 입력값 삭제, 평균 수식은 빈값 오류 방지
    For c = 3 To 11
        With ws.Cells(tot3 + 1, c)
            If .HasFormula Then
                f = .Formula
                If UCase$(Left$(f, 9)) = "=AVERAGE(" And InStr(UCase$(f), "IFERROR") = 0 Then .Formula = "=IFERROR(" & Mid$(f, 2) & ","""")"
            Else
                .ClearContents
            End If
        End With
    Next c
    ' 오른쪽 연료/통행료 표: 수기 입력값 삭제 (수식은 유지)
    r = FindRow(ws, 13, "이름", 30)
    If r > 0 Then
        Dim rr As Long
        For rr = r + 1 To r + 12
            For c = 14 To 24
                With ws.Cells(rr, c)
                    If Not .HasFormula Then If Not IsEmpty(.Value) Then .ClearContents
                End With
            Next c
            If Cs(ws.Cells(rr, 13).Value) = "합계" Then Exit For
        Next rr
    End If

    ' (4) 지역 x 일자 매트릭스
    Dim hdr4 As Long, endR As Long, lastDC As Long, sumC As Long, nOldD As Long, k As Long
    hdr4 = FindRow(ws, 2, "지역", tot3 + 2)
    If hdr4 = 0 Then Err.Raise vbObjectError + 12, , "종합: 지역x일자 표를 찾을 수 없습니다."
    endR = FindRow(ws, 3, "합계", hdr4 + 1)
    lastDC = 4
    Do While IsDate(ws.Cells(hdr4, lastDC + 1).Value): lastDC = lastDC + 1: Loop
    nOldD = lastDC - 3
    If nd > nOldD Then
        k = nd - nOldD
        ws.Range(ws.Cells(hdr4, lastDC + 1), ws.Cells(endR, lastDC + k)).Insert Shift:=xlToRight
        ws.Range(ws.Cells(hdr4 + 1, lastDC), ws.Cells(endR, lastDC)).Copy ws.Range(ws.Cells(hdr4 + 1, lastDC + 1), ws.Cells(endR, lastDC + k))
        ws.Range(ws.Cells(hdr4, lastDC), ws.Cells(hdr4, lastDC)).Copy
        ws.Range(ws.Cells(hdr4, lastDC + 1), ws.Cells(hdr4, lastDC + k)).PasteSpecial xlPasteFormats
        Application.CutCopyMode = False
    ElseIf nd < nOldD Then
        ws.Range(ws.Cells(hdr4, 4 + nd), ws.Cells(endR, lastDC)).Delete Shift:=xlToLeft
    End If
    sumC = 4 + nd
    For i = 1 To nd: ws.Cells(hdr4, 3 + i).Value = dd(i): Next i
    For r = hdr4 + 1 To endR
        If ws.Cells(r, sumC).HasFormula Then ws.Cells(r, sumC).Formula = "=SUM(D" & r & ":" & ColL(sumC - 1) & r & ")"
    Next r
End Sub

'--------------------------------------------------------------------------
' 방문일 이력 시트(배송지역방문일 / 월별 배송지역 방문영업일)에 신규 월 추가
'--------------------------------------------------------------------------
Private Function AppendVisits(ws As Worksheet, ByVal lastR As Long, mast() As Variant, ByVal nm2 As Long, _
                              ByVal yy As Long, ByVal mm As Long, ByVal byArea As Boolean) As Long
    Dim dict As Object, i As Long, key As String, keys() As String, n As Long, kk As Variant
    Dim out() As Variant, parts() As String, nc As Long, r As Long
    Set dict = CreateObject("Scripting.Dictionary")
    For i = 1 To nm2
        If byArea Then
            key = Format(mast(i, 1), "yyyymmdd") & Chr(1) & mast(i, 7) & Chr(1) & mast(i, 6) & Chr(1) & mast(i, 5)
        Else
            key = Format(mast(i, 1), "yyyymmdd") & Chr(1) & mast(i, 6) & Chr(1) & mast(i, 5)
        End If
        If Not dict.Exists(key) Then dict(key) = 1
    Next i
    n = dict.Count
    ReDim keys(1 To n)
    i = 0
    For Each kk In dict.Keys: i = i + 1: keys(i) = CStr(kk): Next kk
    QuickSortStr keys, 1, n
    nc = IIf(byArea, 6, 5)
    ReDim out(1 To n, 1 To nc)
    For i = 1 To n
        parts = Split(keys(i), Chr(1))
        out(i, 1) = yy & "년"
        out(i, 2) = mm & "월"
        out(i, 3) = DateSerial(CInt(Left$(parts(0), 4)), CInt(Mid$(parts(0), 5, 2)), CInt(Right$(parts(0), 2)))
        If byArea Then
            out(i, 4) = parts(1): out(i, 5) = parts(2): out(i, 6) = parts(3)
        Else
            out(i, 4) = parts(1): out(i, 5) = parts(2)
        End If
    Next i
    ws.Range(ws.Cells(lastR, 1), ws.Cells(lastR, nc)).Copy
    ws.Range(ws.Cells(lastR + 1, 1), ws.Cells(lastR + n, nc)).PasteSpecial xlPasteFormats
    Application.CutCopyMode = False
    ws.Range(ws.Cells(lastR + 1, 1), ws.Cells(lastR + n, nc)).Value = out
    AppendVisits = lastR + n
End Function

'--------------------------------------------------------------------------
' 지방지역 방문일 : 신규 월 열 추가
'--------------------------------------------------------------------------
Private Sub UpdateVisitSheet(ws As Worksheet, ByVal yy As Long, ByVal mm As Long, ByVal nd As Long, _
                             ByVal hOld As Long, ByVal hNew As Long, ByVal mOld As Long, ByVal mNew As Long)
    Dim avgC As Long, lastM As Long, newC As Long, anchorOld As Long, lastR As Long, r As Long, yr2 As Long
    Dim f As String, nl As String, ol As String, al As String, anNew As String, lab As String
    avgC = ws.Cells(3, ws.Columns.Count).End(xlToLeft).Column
    If Cs(ws.Cells(3, avgC).Value) <> "평균" Then Err.Raise vbObjectError + 20, , "지방지역 방문일: 평균 열을 찾을 수 없습니다."
    lastM = avgC - 1: newC = avgC
    anchorOld = ws.Cells(1, ws.Columns.Count).End(xlToLeft).Column
    lastR = LastRowOf(ws, 1)
    yr2 = FindRow(ws, 1, "권역", 4) - 1
    ws.Range(ws.Cells(1, newC), ws.Cells(lastR, newC)).Insert Shift:=xlToRight
    ws.Range(ws.Cells(1, lastM), ws.Cells(lastR, lastM)).Copy ws.Cells(1, newC)
    Application.CutCopyMode = False
    ws.Columns(newC).ColumnWidth = ws.Columns(lastM).ColumnWidth
    ol = ColL(lastM): nl = ColL(newC): al = ColL(anchorOld)
    If mm = 1 Then anNew = nl Else anNew = al
    ws.Cells(1, newC).ClearContents
    If yr2 > 1 Then ws.Cells(yr2, newC).ClearContents
    If mm = 1 Then
        ws.Cells(1, newC).Value = yy & "년"
        If yr2 > 1 Then ws.Cells(yr2, newC).Value = yy & "년"
    End If
    For r = 2 To lastR
        If ws.Cells(r, lastM).HasFormula Then
            f = ws.Cells(r, lastM).Formula
            f = Replace(f, al & "$", "{ANC}$")
            f = Replace(f, ol & "$", nl & "$")
            f = Replace(f, "{ANC}$", anNew & "$")
            f = Replace(f, "$" & hOld, "$" & hNew)
            f = Replace(f, "$" & mOld, "$" & mNew)
            ws.Cells(r, newC).Formula = f
        ElseIf Cs(ws.Cells(r, 1).Value) = "영업일" Then
            ws.Cells(r, newC).Value = nd
        ElseIf Cs(ws.Cells(r, 1).Value) = "권역" Then
            ws.Cells(r, newC).Value = mm & "월"
        End If
        ' 평균 열 (12개월 이동평균)
        If ws.Cells(r, newC + 1).HasFormula Then
            If UCase$(Left$(ws.Cells(r, newC + 1).Formula, 9)) = "=AVERAGE(" Then
                ws.Cells(r, newC + 1).Formula = "=AVERAGE(" & ColL(newC - 11) & r & ":" & nl & r & ")"
            End If
        End If
    Next r
End Sub

'--------------------------------------------------------------------------
' 지방 지역별 배송건수 : 신규 월 열 추가 (전월 열은 값으로 고정)
'--------------------------------------------------------------------------
Private Sub UpdateCountSheet(ws As Worksheet, ByVal yy As Long, ByVal mm As Long, ByVal newLast As Long)
    Dim lastC As Long, newC As Long, r As Long, f As String, lastR As Long
    lastC = ws.Cells(2, ws.Columns.Count).End(xlToLeft).Column
    newC = lastC + 1
    lastR = LastRowOf(ws, 1)
    ws.Range(ws.Cells(2, newC), ws.Cells(lastR, newC)).Insert Shift:=xlToRight
    ws.Range(ws.Cells(2, lastC), ws.Cells(lastR, lastC)).Copy ws.Cells(2, newC)
    Application.CutCopyMode = False
    ws.Columns(newC).ColumnWidth = ws.Columns(lastC).ColumnWidth
    ws.Cells(2, newC).Value = Right$(CStr(yy), 2) & "." & Format(mm, "00") & "월"
    For r = 3 To lastR
        If Not ws.Cells(r, lastC).HasFormula And Cs(ws.Cells(r, 2).Value) <> "" Then
            ws.Cells(r, newC).Formula = "=COUNTIF(마스터!$G$2:$G$" & newLast & ",'지방 지역별 배송건수'!$B" & r & ")"
        End If
    Next r
End Sub

'--------------------------------------------------------------------------
' Issue 시트 : 월별 시계열 열 추가 + 연도(FY) 비교 블록
'--------------------------------------------------------------------------
Private Sub UpdateIssue(wb As Workbook, ByVal mm As Long)
    Dim ws As Worksheet, hdr As Long, r As Long, i As Long, lastHC As Long, sumC As Long, lastM As Long, newC As Long
    Set ws = wb.Worksheets("Issue")
    For r = 100 To 300
        If Cs(ws.Cells(r, 2).Value) = "구분" And Cs(ws.Cells(r, 3).Value) = "지역" Then hdr = r: Exit For
    Next r
    If hdr = 0 Then Err.Raise vbObjectError + 30, , "Issue: 월별 시계열 표(구분/지역)를 찾을 수 없습니다."
    lastHC = ws.Cells(hdr, ws.Columns.Count).End(xlToLeft).Column
    If Cs(ws.Cells(hdr, lastHC).Value) <> "합계" Then Err.Raise vbObjectError + 31, , "Issue: 합계 열을 찾을 수 없습니다."
    sumC = lastHC: lastM = sumC - 1: newC = sumC

    ' 새 열 삽입 (합계 열이 오른쪽으로 밀림)
    ws.Range(ws.Cells(hdr - 1, newC), ws.Cells(hdr + 40, newC)).Insert Shift:=xlToRight
    ws.Range(ws.Cells(hdr - 1, lastM), ws.Cells(hdr + 40, lastM)).Copy ws.Cells(hdr - 1, newC)
    Application.CutCopyMode = False
    ws.Columns(newC).ColumnWidth = ws.Columns(lastM).ColumnWidth
    ws.Cells(hdr - 1, newC).ClearContents
    ws.Cells(hdr, newC).Value = mm & "월"
    For i = 0 To 8
        ws.Cells(hdr + 1 + i, newC).Formula = "=종합!C" & (3 + i)
        ws.Cells(hdr + 11 + i, newC).Formula = "=종합!D" & (3 + i)
        ws.Cells(hdr + 21 + i, newC).Formula = "=종합!E" & (3 + i)
    Next i
    ' 합계 열 = 최근 12개월
    For i = 0 To 8
        ws.Cells(hdr + 1 + i, newC + 1).Formula = "=SUM(" & ColL(newC - 11) & (hdr + 1 + i) & ":" & ColL(newC) & (hdr + 1 + i) & ")"
        ws.Cells(hdr + 11 + i, newC + 1).Formula = "=SUM(" & ColL(newC - 11) & (hdr + 11 + i) & ":" & ColL(newC) & (hdr + 11 + i) & ")"
        ws.Cells(hdr + 21 + i, newC + 1).Formula = "=SUM(" & ColL(newC - 11) & (hdr + 21 + i) & ":" & ColL(newC) & (hdr + 21 + i) & ")"
    Next i

    UpdateFY ws, hdr, newC, mm
End Sub

' 전월 열의 "종합/마스터 링크" 수식을 값으로 고정 (마스터 교체 전에 먼저 실행해야 함)
Private Sub FreezePrevMonth(wb As Workbook)
    Dim ws As Worksheet, hdr As Long, r As Long, i As Long, lastHC As Long, lastM As Long, lastC As Long, lastR As Long
    Set ws = wb.Worksheets("Issue")
    For r = 100 To 300
        If Cs(ws.Cells(r, 2).Value) = "구분" And Cs(ws.Cells(r, 3).Value) = "지역" Then hdr = r: Exit For
    Next r
    If hdr > 0 Then
        lastHC = ws.Cells(hdr, ws.Columns.Count).End(xlToLeft).Column
        lastM = lastHC - 1
        For i = 0 To 8
            FreezeCell ws.Cells(hdr + 1 + i, lastM)
            FreezeCell ws.Cells(hdr + 11 + i, lastM)
            FreezeCell ws.Cells(hdr + 21 + i, lastM)
        Next i
    End If
    Set ws = wb.Worksheets("지방 지역별 배송건수")
    lastC = ws.Cells(2, ws.Columns.Count).End(xlToLeft).Column
    lastR = LastRowOf(ws, 1)
    For r = 3 To lastR
        If ws.Cells(r, lastC).HasFormula Then
            If InStr(ws.Cells(r, lastC).Formula, "COUNTIF(") > 0 Then ws.Cells(r, lastC).Value = ws.Cells(r, lastC).Value
        End If
    Next r
End Sub

Private Sub FreezeCell(c As Range)
    If c.HasFormula Then c.Value = c.Value
End Sub

Private Function FindFYRow(ws As Worksheet, ByVal startRow As Long) As Long
    Dim r As Long
    For r = startRow To startRow + 80
        If UCase$(Left$(Cs(ws.Cells(r, 4).Value), 2)) = "FY" Then FindFYRow = r: Exit Function
    Next r
    FindFYRow = 0
End Function

Private Sub UpdateFY(ws As Worksheet, ByVal hdr As Long, ByVal newC As Long, ByVal mm As Long)
    Dim fy As Variant, b As Long, kk As Long, r As Long, c0 As Long, k As Long
    Dim fy1 As Long, fy2 As Long, rows1 As Long, rows2 As Long, lab As String, rr As Variant, set1 As Long
    fy1 = FindFYRow(ws, hdr + 41)
    If fy1 = 0 Then Exit Sub
    fy2 = FindFYRow(ws, fy1 + 14)
    If fy2 = 0 Then Exit Sub
    fy = Array(4, 9, 14, 19, 24)          ' 각 블록의 첫 FY 열 (D, I, N, S, X)
    k = ((mm - 11) + 12) Mod 12           ' 11월=0 ... 10월=11
    Dim hRow As Variant, h As Long, s As Long

    If mm = 11 Then
        ' 새 회계연도 시작: FY 열을 한 칸씩 왼쪽으로 이동 (가장 오래된 FY 제거)
        For Each hRow In Array(fy1, fy2)
            h = CLng(hRow)
            For b = 0 To 4
                c0 = fy(b)
                lab = Cs(ws.Cells(h, c0 + 3).Value)
                For kk = 0 To 2
                    ws.Cells(h, c0 + kk).Value = ws.Cells(h, c0 + kk + 1).Value
                Next kk
                If UCase$(Left$(lab, 2)) = "FY" And IsNumeric(Right$(lab, 2)) Then
                    ws.Cells(h, c0 + 3).Value = "FY" & (CLng(Right$(lab, 2)) + 1)
                End If
                For r = h + 2 To h + 13
                    For kk = 0 To 2
                        If Not ws.Cells(r, c0 + kk).HasFormula Then ws.Cells(r, c0 + kk).Value = ws.Cells(r, c0 + kk + 1).Value
                    Next kk
                    ws.Cells(r, c0 + 3).ClearContents
                Next r
            Next b
        Next hRow
    End If

    ' 해당 월 값 입력 (Issue 월별 시계열의 Sum 행)
    Dim r1 As Long, r2 As Long
    r1 = fy1 + 2 + k: r2 = fy2 + 2 + k
    For b = 0 To 4
        ws.Cells(r1, fy(b) + 3).Formula = "=" & ColL(newC) & (hdr + 21 + b)
    Next b
    For b = 0 To 3
        ws.Cells(r2, fy(b) + 3).Formula = "=" & ColL(newC) & (hdr + 21 + 5 + b)
    Next b
    ' Total 블록: 모든 지역 합
    ws.Cells(r2, fy(4) + 3).Formula = "=SUM(" & ColL(fy(0) + 3) & r1 & "," & ColL(fy(1) + 3) & r1 & "," & ColL(fy(2) + 3) & r1 & "," & _
        ColL(fy(3) + 3) & r1 & "," & ColL(fy(4) + 3) & r1 & "," & ColL(fy(0) + 3) & r2 & "," & ColL(fy(1) + 3) & r2 & "," & _
        ColL(fy(2) + 3) & r2 & "," & ColL(fy(3) + 3) & r2 & ")"
End Sub

Add-Type -AssemblyName System.Drawing

$OutputDir = Join-Path $PSScriptRoot "png"
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

function New-Canvas {
  param(
    [int]$Width,
    [int]$Height
  )

  $bmp = New-Object System.Drawing.Bitmap $Width, $Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
  $g.Clear([System.Drawing.Color]::White)
  return @{ Bitmap = $bmp; Graphics = $g }
}

function Save-Canvas {
  param(
    [hashtable]$Canvas,
    [string]$Path
  )

  $Canvas.Bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
  $Canvas.Graphics.Dispose()
  $Canvas.Bitmap.Dispose()
}

function New-Font {
  param(
    [string]$Family = "Times New Roman",
    [float]$Size = 14,
    [System.Drawing.FontStyle]$Style = [System.Drawing.FontStyle]::Regular
  )
  return New-Object System.Drawing.Font($Family, $Size, $Style)
}

function Center-Text {
  param(
    [System.Drawing.Graphics]$Graphics,
    [string]$Text,
    [System.Drawing.Font]$Font,
    [System.Drawing.Brush]$Brush,
    [float]$Y
  )
  $size = $Graphics.MeasureString($Text, $Font)
  $x = ($Graphics.VisibleClipBounds.Width - $size.Width) / 2
  $Graphics.DrawString($Text, $Font, $Brush, $x, $Y)
}

function Draw-TitleBlock {
  param(
    [System.Drawing.Graphics]$Graphics,
    [string]$SectionTitle,
    [string]$Caption
  )
  $brush = [System.Drawing.Brushes]::Black
  Center-Text -Graphics $Graphics -Text "CHAPTER 4. SYSTEM ANALYSIS" -Font (New-Font -Size 26 -Style Bold) -Brush $brush -Y 22
  if ($SectionTitle) {
    Center-Text -Graphics $Graphics -Text $SectionTitle -Font (New-Font -Size 18 -Style Bold) -Brush $brush -Y 84
  }
  if ($Caption) {
    Center-Text -Graphics $Graphics -Text $Caption -Font (New-Font -Size 18 -Style Italic) -Brush $brush -Y 1100
  }
}

function Draw-Actor {
  param(
    [System.Drawing.Graphics]$Graphics,
    [float]$X,
    [float]$Y,
    [string]$Label
  )

  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)
  $brush = [System.Drawing.Brushes]::Black
  $Graphics.DrawEllipse($pen, $X + 22, $Y, 24, 24)
  $Graphics.DrawLine($pen, $X + 34, $Y + 24, $X + 34, $Y + 72)
  $Graphics.DrawLine($pen, $X, $Y + 42, $X + 68, $Y + 42)
  $Graphics.DrawLine($pen, $X + 34, $Y + 72, $X + 8, $Y + 106)
  $Graphics.DrawLine($pen, $X + 34, $Y + 72, $X + 60, $Y + 106)
  $font = New-Font -Size 14
  $size = $Graphics.MeasureString($Label, $font)
  $Graphics.DrawString($Label, $font, $brush, $X + 34 - ($size.Width / 2), $Y + 112)
  $pen.Dispose()
}

function Draw-EllipseUseCase {
  param(
    [System.Drawing.Graphics]$Graphics,
    [float]$X,
    [float]$Y,
    [float]$W,
    [float]$H,
    [string]$Text
  )

  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)
  $font = New-Font -Size 12
  $brush = [System.Drawing.Brushes]::Black
  $Graphics.DrawEllipse($pen, $X, $Y, $W, $H)
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = [System.Drawing.StringAlignment]::Center
  $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
  $Graphics.DrawString($Text, $font, $brush, (New-Object System.Drawing.RectangleF($X, $Y, $W, $H)), $sf)
  $pen.Dispose()
  $font.Dispose()
  $sf.Dispose()
}

function Draw-RectNode {
  param(
    [System.Drawing.Graphics]$Graphics,
    [float]$X,
    [float]$Y,
    [float]$W,
    [float]$H,
    [string]$Text,
    [int]$FontSize = 13
  )
  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)
  $font = New-Font -Size $FontSize
  $brush = [System.Drawing.Brushes]::Black
  $Graphics.DrawRectangle($pen, $X, $Y, $W, $H)
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = [System.Drawing.StringAlignment]::Center
  $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
  $Graphics.DrawString($Text, $font, $brush, (New-Object System.Drawing.RectangleF($X, $Y, $W, $H)), $sf)
  $pen.Dispose()
  $font.Dispose()
  $sf.Dispose()
}

function Draw-Diamond {
  param(
    [System.Drawing.Graphics]$Graphics,
    [float]$X,
    [float]$Y,
    [float]$W,
    [float]$H,
    [string]$Text
  )
  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)
  $font = New-Font -Size 12 -Style Bold
  $brush = [System.Drawing.Brushes]::Black
  $points = [System.Drawing.PointF[]]@(
    (New-Object System.Drawing.PointF -ArgumentList ([single]($X + ($W / 2))), ([single]$Y)),
    (New-Object System.Drawing.PointF -ArgumentList ([single]($X + $W)), ([single]($Y + ($H / 2)))),
    (New-Object System.Drawing.PointF -ArgumentList ([single]($X + ($W / 2))), ([single]($Y + $H))),
    (New-Object System.Drawing.PointF -ArgumentList ([single]$X, [single]($Y + ($H / 2))))
  )
  $Graphics.DrawPolygon($pen, $points)
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = [System.Drawing.StringAlignment]::Center
  $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
  $rect = New-Object System.Drawing.RectangleF -ArgumentList ([single]($X + 10)), ([single]($Y + 10)), ([single]($W - 20)), ([single]($H - 20))
  $Graphics.DrawString($Text, $font, $brush, $rect, $sf)
  $pen.Dispose()
  $font.Dispose()
  $sf.Dispose()
}

function Draw-ArrowLine {
  param(
    [System.Drawing.Graphics]$Graphics,
    [float]$X1,
    [float]$Y1,
    [float]$X2,
    [float]$Y2,
    [string]$Label = "",
    [switch]$Dashed
  )

  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)
  if ($Dashed) {
    $pen.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
  }
  $pen.CustomEndCap = New-Object System.Drawing.Drawing2D.AdjustableArrowCap(4, 6)
  $Graphics.DrawLine($pen, $X1, $Y1, $X2, $Y2)
  if ($Label) {
    $font = New-Font -Size 11
    $brush = [System.Drawing.Brushes]::Black
    $mx = ($X1 + $X2) / 2
    $my = ($Y1 + $Y2) / 2 - 12
    $Graphics.DrawString($Label, $font, $brush, $mx, $my)
    $font.Dispose()
  }
  $pen.Dispose()
}

function Draw-UseCaseDiagram {
  $canvas = New-Canvas -Width 1500 -Height 1150
  $g = $canvas.Graphics
  Draw-TitleBlock -Graphics $g -SectionTitle "4.1 Usecase diagram" -Caption "Figure 19. Use case diagram"

  Draw-Actor -Graphics $g -X 80 -Y 470 -Label "User"
  Draw-Actor -Graphics $g -X 1250 -Y 220 -Label "Admin"

  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)
  $fontBox = New-Font -Size 14 -Style Bold
  $g.DrawRectangle($pen, 250, 120, 500, 820)
  $g.DrawString("Photo studio application", $fontBox, [System.Drawing.Brushes]::Black, 410, 132)

  $g.DrawRectangle($pen, 980, 120, 420, 360)
  $g.DrawString("Photo studio application", $fontBox, [System.Drawing.Brushes]::Black, 1095, 132)

  $leftCases = @(
    @{ X = 385; Y = 190; W = 145; H = 46; T = "Register" },
    @{ X = 385; Y = 255; W = 145; H = 46; T = "Login" },
    @{ X = 350; Y = 330; W = 210; H = 50; T = "Book Photo Session" },
    @{ X = 350; Y = 410; W = 210; H = 50; T = "Chat with Admin" },
    @{ X = 365; Y = 495; W = 180; H = 48; T = "View Profile" },
    @{ X = 355; Y = 575; W = 200; H = 48; T = "View Booking History" },
    @{ X = 370; Y = 655; W = 170; H = 48; T = "View My Photos" },
    @{ X = 335; Y = 740; W = 240; H = 50; T = "Edit / Crop Photo" },
    @{ X = 355; Y = 825; W = 200; H = 48; T = "Save to Device" },
    @{ X = 355; Y = 890; W = 200; H = 48; T = "Save to Cloud" }
  )

  foreach ($c in $leftCases) {
    Draw-EllipseUseCase -Graphics $g -X $c.X -Y $c.Y -W $c.W -H $c.H -Text $c.T
    Draw-ArrowLine -Graphics $g -X1 150 -Y1 520 -X2 $c.X -Y2 ($c.Y + ($c.H / 2))
  }

  $smallCases = @(
    @{ X = 610; Y = 332; W = 110; H = 36; T = "Select date" },
    @{ X = 610; Y = 380; W = 110; H = 36; T = "Select time" },
    @{ X = 610; Y = 428; W = 110; H = 36; T = "Select type" },
    @{ X = 610; Y = 740; W = 120; H = 36; T = "Pick image" },
    @{ X = 610; Y = 790; W = 120; H = 36; T = "Crop" }
  )

  foreach ($s in $smallCases) {
    Draw-EllipseUseCase -Graphics $g -X $s.X -Y $s.Y -W $s.W -H $s.H -Text $s.T
  }

  Draw-ArrowLine -Graphics $g -X1 560 -Y1 355 -X2 610 -Y2 350 -Label "<<include>>"
  Draw-ArrowLine -Graphics $g -X1 560 -Y1 355 -X2 610 -Y2 398 -Label "<<include>>"
  Draw-ArrowLine -Graphics $g -X1 560 -Y1 355 -X2 610 -Y2 446 -Label "<<include>>"
  Draw-ArrowLine -Graphics $g -X1 575 -Y1 765 -X2 610 -Y2 758 -Label "<<include>>"
  Draw-ArrowLine -Graphics $g -X1 575 -Y1 765 -X2 610 -Y2 808 -Label "<<include>>"

  $rightCases = @(
    @{ X = 1085; Y = 190; W = 200; H = 50; T = "Manage Users" },
    @{ X = 1085; Y = 270; W = 200; H = 50; T = "View Bookings" },
    @{ X = 1085; Y = 350; W = 200; H = 50; T = "Upload User Photos" },
    @{ X = 1095; Y = 430; W = 180; H = 40; T = "Open Chat" }
  )

  foreach ($c in $rightCases) {
    Draw-EllipseUseCase -Graphics $g -X $c.X -Y $c.Y -W $c.W -H $c.H -Text $c.T
    Draw-ArrowLine -Graphics $g -X1 1285 -Y1 270 -X2 $c.X -Y2 ($c.Y + ($c.H / 2))
  }

  $g.DrawString("4.1 Usecase diagram", (New-Font -Size 20 -Style Bold), [System.Drawing.Brushes]::Black, 98, 980)

  $pen.Dispose()
  $fontBox.Dispose()
  Save-Canvas -Canvas $canvas -Path (Join-Path $OutputDir "use_case.png")
}

function Draw-ErdDiagram {
  $canvas = New-Canvas -Width 1500 -Height 1150
  $g = $canvas.Graphics
  Draw-TitleBlock -Graphics $g -SectionTitle "4.2 ERD" -Caption "Figure 20. ER diagram"

  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)
  $fontHeader = New-Font -Size 14 -Style Bold
  $fontText = New-Font -Size 12

  $entities = @(
    @{ Name = "USERS"; X = 90; Y = 180; W = 240; H = 220; Fields = @("uid (PK)", "name", "email", "role") },
    @{ Name = "BOOKINGS"; X = 90; Y = 540; W = 260; H = 230; Fields = @("bookingId (PK)", "userId (FK)", "dateTime", "photoType", "price", "createdAt") },
    @{ Name = "CONVERSATIONS"; X = 540; Y = 180; W = 310; H = 220; Fields = @("conversationId (PK)", "participants", "userName", "lastMessage", "lastMessageTime") },
    @{ Name = "MESSAGES"; X = 540; Y = 540; W = 310; H = 260; Fields = @("messageId (PK)", "conversationId (FK)", "senderId (FK)", "type", "text", "imageUrl", "timestamp") },
    @{ Name = "USER_PHOTOS"; X = 1050; Y = 200; W = 290; H = 260; Fields = @("photoId (PK)", "userId (FK)", "userName", "imageUrl", "uploadedAt", "uploadedBy", "fileName", "isEdited") }
  )

  foreach ($e in $entities) {
    $g.DrawRectangle($pen, $e.X, $e.Y, $e.W, $e.H)
    $g.DrawRectangle($pen, $e.X, $e.Y, $e.W, 38)
    $g.DrawString($e.Name, $fontHeader, [System.Drawing.Brushes]::Black, $e.X + 8, $e.Y + 8)
    $y = $e.Y + 54
    foreach ($field in $e.Fields) {
      $g.DrawString($field, $fontText, [System.Drawing.Brushes]::Black, $e.X + 12, $y)
      $y += 24
    }
  }

  Draw-ArrowLine -Graphics $g -X1 210 -Y1 400 -X2 210 -Y2 540
  $g.DrawString("1", $fontHeader, [System.Drawing.Brushes]::Black, 222, 418)
  $g.DrawString("N", $fontHeader, [System.Drawing.Brushes]::Black, 222, 518)
  $g.DrawString("places", $fontText, [System.Drawing.Brushes]::Black, 240, 465)

  Draw-ArrowLine -Graphics $g -X1 330 -Y1 280 -X2 540 -Y2 280
  $g.DrawString("1", $fontHeader, [System.Drawing.Brushes]::Black, 350, 255)
  $g.DrawString("N", $fontHeader, [System.Drawing.Brushes]::Black, 510, 255)
  $g.DrawString("sends", $fontText, [System.Drawing.Brushes]::Black, 410, 248)

  Draw-ArrowLine -Graphics $g -X1 695 -Y1 400 -X2 695 -Y2 540
  $g.DrawString("1", $fontHeader, [System.Drawing.Brushes]::Black, 708, 418)
  $g.DrawString("N", $fontHeader, [System.Drawing.Brushes]::Black, 708, 518)
  $g.DrawString("contains", $fontText, [System.Drawing.Brushes]::Black, 730, 464)

  Draw-ArrowLine -Graphics $g -X1 330 -Y1 240 -X2 1050 -Y2 240
  $g.DrawString("1", $fontHeader, [System.Drawing.Brushes]::Black, 350, 215)
  $g.DrawString("N", $fontHeader, [System.Drawing.Brushes]::Black, 1020, 215)
  $g.DrawString("owns", $fontText, [System.Drawing.Brushes]::Black, 680, 210)

  $note = "Notes:`n- user_photos metadata is stored in Firestore`n- image files are stored in Firebase/Supabase storage`n- bookings.dateTime is currently an ISO string"
  Draw-RectNode -Graphics $g -X 980 -Y 620 -W 400 -H 150 -Text $note -FontSize 12

  Save-Canvas -Canvas $canvas -Path (Join-Path $OutputDir "erd.png")
  $pen.Dispose()
  $fontHeader.Dispose()
  $fontText.Dispose()
}

function Draw-ActivityDiagram {
  $canvas = New-Canvas -Width 1500 -Height 1450
  $g = $canvas.Graphics
  Draw-TitleBlock -Graphics $g -SectionTitle "4.3 Activity diagram" -Caption "Figure 21. Activity diagram"

  $fontLabel = New-Font -Size 12
  $g.FillEllipse([System.Drawing.Brushes]::Black, 720, 110, 30, 30)
  Draw-RectNode -Graphics $g -X 630 -Y 180 -W 210 -H 50 -Text "Home screen"
  Draw-RectNode -Graphics $g -X 610 -Y 270 -W 250 -H 50 -Text "Login / Register"
  Draw-Diamond -Graphics $g -X 625 -Y 360 -W 220 -H 110 -Text "Registered user?"
  Draw-RectNode -Graphics $g -X 150 -Y 390 -W 230 -H 50 -Text "Register"
  Draw-RectNode -Graphics $g -X 120 -Y 500 -W 290 -H 70 -Text "Create users document`nwith role = user"
  Draw-RectNode -Graphics $g -X 620 -Y 520 -W 230 -H 50 -Text "Firebase Auth Login"
  Draw-RectNode -Graphics $g -X 630 -Y 620 -W 210 -H 50 -Text "Read users.role"
  Draw-Diamond -Graphics $g -X 650 -Y 730 -W 170 -H 100 -Text "Role?"

  Draw-RectNode -Graphics $g -X 90 -Y 900 -W 520 -H 70 -Text "User flow: MainLayout"
  Draw-RectNode -Graphics $g -X 90 -Y 1010 -W 520 -H 90 -Text "Booking: select date, check free slots,`nselect type and save to Firestore"
  Draw-RectNode -Graphics $g -X 90 -Y 1130 -W 520 -H 80 -Text "Chat: send text or image message"
  Draw-RectNode -Graphics $g -X 90 -Y 1240 -W 520 -H 90 -Text "Profile + Photo editor: view photos/history,`nedit photo, save to cloud or device"

  Draw-RectNode -Graphics $g -X 900 -Y 900 -W 500 -H 70 -Text "Admin flow: AdminPage"
  Draw-RectNode -Graphics $g -X 900 -Y 1010 -W 500 -H 90 -Text "Users list: popup, chat, delete"
  Draw-RectNode -Graphics $g -X 900 -Y 1130 -W 500 -H 90 -Text "Bookings list: group by user, view history"
  Draw-RectNode -Graphics $g -X 900 -Y 1250 -W 500 -H 90 -Text "Upload photo: Supabase user_photos +`nFirestore user_photos metadata"

  $g.FillEllipse([System.Drawing.Brushes]::Black, 720, 1360, 30, 30)

  Draw-ArrowLine -Graphics $g -X1 735 -Y1 140 -X2 735 -Y2 180
  Draw-ArrowLine -Graphics $g -X1 735 -Y1 230 -X2 735 -Y2 270
  Draw-ArrowLine -Graphics $g -X1 735 -Y1 320 -X2 735 -Y2 360

  Draw-ArrowLine -Graphics $g -X1 625 -Y1 415 -X2 380 -Y2 415 -Label "No"
  Draw-ArrowLine -Graphics $g -X1 265 -Y1 440 -X2 265 -Y2 500
  Draw-ArrowLine -Graphics $g -X1 410 -Y1 535 -X2 620 -Y2 545
  Draw-ArrowLine -Graphics $g -X1 735 -Y1 470 -X2 735 -Y2 520 -Label "Yes"
  Draw-ArrowLine -Graphics $g -X1 735 -Y1 570 -X2 735 -Y2 620
  Draw-ArrowLine -Graphics $g -X1 735 -Y1 670 -X2 735 -Y2 730

  Draw-ArrowLine -Graphics $g -X1 650 -Y1 780 -X2 350 -Y2 900 -Label "user"
  Draw-ArrowLine -Graphics $g -X1 820 -Y1 780 -X2 1150 -Y2 900 -Label "admin"

  Draw-ArrowLine -Graphics $g -X1 350 -Y1 970 -X2 350 -Y2 1010
  Draw-ArrowLine -Graphics $g -X1 350 -Y1 1100 -X2 350 -Y2 1130
  Draw-ArrowLine -Graphics $g -X1 350 -Y1 1210 -X2 350 -Y2 1240
  Draw-ArrowLine -Graphics $g -X1 350 -Y1 1330 -X2 735 -Y2 1375

  Draw-ArrowLine -Graphics $g -X1 1150 -Y1 970 -X2 1150 -Y2 1010
  Draw-ArrowLine -Graphics $g -X1 1150 -Y1 1100 -X2 1150 -Y2 1130
  Draw-ArrowLine -Graphics $g -X1 1150 -Y1 1220 -X2 1150 -Y2 1250
  Draw-ArrowLine -Graphics $g -X1 1150 -Y1 1340 -X2 750 -Y2 1375

  $fontLabel.Dispose()
  Save-Canvas -Canvas $canvas -Path (Join-Path $OutputDir "activity.png")
}

function Draw-SequenceFrame {
  param(
    [System.Drawing.Graphics]$Graphics,
    [string]$Title,
    [string]$Caption,
    [array]$Participants,
    [array]$Messages,
    [int]$Width = 1500,
    [int]$Height = 1150
  )

  $canvas = New-Canvas -Width $Width -Height $Height
  $g = $canvas.Graphics
  Draw-TitleBlock -Graphics $g -SectionTitle $Title -Caption $Caption

  $font = New-Font -Size 12
  $header = New-Font -Size 13 -Style Bold
  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)

  $top = 160
  $lineTop = 220
  $lineBottom = $Height - 140
  $xPositions = @{}

  foreach ($p in $Participants) {
    Draw-RectNode -Graphics $g -X $p.X -Y $top -W $p.W -H 42 -Text $p.Name -FontSize 12
    $cx = $p.X + ($p.W / 2)
    $xPositions[$p.Name] = $cx
    $dashPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 1)
    $dashPen.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
    $g.DrawLine($dashPen, $cx, $lineTop, $cx, $lineBottom)
    $dashPen.Dispose()
  }

  foreach ($m in $Messages) {
    $x1 = $xPositions[$m.From]
    $x2 = $xPositions[$m.To]
    Draw-ArrowLine -Graphics $g -X1 $x1 -Y1 $m.Y -X2 $x2 -Y2 $m.Y -Label $m.Text -Dashed:($m.Dashed)
  }

  $pen.Dispose()
  $font.Dispose()
  $header.Dispose()
  return $canvas
}

function Draw-SequenceBooking {
  $participants = @(
    @{ Name = "User"; X = 60; W = 160 },
    @{ Name = "Flutter App"; X = 360; W = 180 },
    @{ Name = "Firebase Auth"; X = 680; W = 180 },
    @{ Name = "Firestore bookings"; X = 1020; W = 220 }
  )
  $messages = @(
    @{ From = "User"; To = "Flutter App"; Y = 270; Text = "Select date" },
    @{ From = "Flutter App"; To = "Firestore bookings"; Y = 360; Text = "Query bookings for selected day" },
    @{ From = "Firestore bookings"; To = "Flutter App"; Y = 450; Text = "Booked slots"; Dashed = $true },
    @{ From = "Flutter App"; To = "User"; Y = 540; Text = "Show free slots"; Dashed = $true },
    @{ From = "User"; To = "Flutter App"; Y = 640; Text = "Choose slot/type and submit" },
    @{ From = "Flutter App"; To = "Firebase Auth"; Y = 730; Text = "Get currentUser" },
    @{ From = "Firebase Auth"; To = "Flutter App"; Y = 810; Text = "user.uid"; Dashed = $true },
    @{ From = "Flutter App"; To = "Firestore bookings"; Y = 900; Text = "bookings.add(...)" },
    @{ From = "Firestore bookings"; To = "Flutter App"; Y = 980; Text = "Success"; Dashed = $true },
    @{ From = "Flutter App"; To = "User"; Y = 1060; Text = "Show success message"; Dashed = $true }
  )
  $canvas = Draw-SequenceFrame -Title "4.4.1 Sequence diagram - Booking" -Caption "Figure 22. Booking sequence" -Participants $participants -Messages $messages
  Save-Canvas -Canvas $canvas -Path (Join-Path $OutputDir "sequence_booking.png")
}

function Draw-SequenceChat {
  $participants = @(
    @{ Name = "User / Admin"; X = 30; W = 180 },
    @{ Name = "Chat UI"; X = 300; W = 150 },
    @{ Name = "Firebase Storage"; X = 560; W = 190 },
    @{ Name = "Firestore messages"; X = 840; W = 220 },
    @{ Name = "Firestore conversations"; X = 1140; W = 250 }
  )
  $messages = @(
    @{ From = "User / Admin"; To = "Chat UI"; Y = 270; Text = "Write message or pick image" },
    @{ From = "Chat UI"; To = "Firestore messages"; Y = 370; Text = "If text: messages.add(...)" },
    @{ From = "Firestore messages"; To = "Chat UI"; Y = 450; Text = "OK"; Dashed = $true },
    @{ From = "Chat UI"; To = "Firebase Storage"; Y = 560; Text = "If image: upload to chat_images" },
    @{ From = "Firebase Storage"; To = "Chat UI"; Y = 640; Text = "downloadURL"; Dashed = $true },
    @{ From = "Chat UI"; To = "Firestore messages"; Y = 730; Text = "messages.add(imageUrl,...)" },
    @{ From = "Firestore messages"; To = "Chat UI"; Y = 810; Text = "OK"; Dashed = $true },
    @{ From = "Chat UI"; To = "Firestore conversations"; Y = 910; Text = "Update metadata on admin side" },
    @{ From = "Firestore conversations"; To = "Chat UI"; Y = 980; Text = "OK"; Dashed = $true },
    @{ From = "Chat UI"; To = "Firestore messages"; Y = 1060; Text = "stream subscribe" },
    @{ From = "Firestore messages"; To = "Chat UI"; Y = 1130; Text = "Realtime update"; Dashed = $true }
  )
  $canvas = Draw-SequenceFrame -Title "4.4.2 Sequence diagram - Chat" -Caption "Figure 23. Chat sequence" -Participants $participants -Messages $messages
  Save-Canvas -Canvas $canvas -Path (Join-Path $OutputDir "sequence_chat.png")
}

function Draw-SequenceAdminUpload {
  $participants = @(
    @{ Name = "Admin"; X = 50; W = 120 },
    @{ Name = "AdminPage"; X = 270; W = 150 },
    @{ Name = "Image Picker"; X = 520; W = 160 },
    @{ Name = "Supabase Storage"; X = 780; W = 200 },
    @{ Name = "Firestore user_photos"; X = 1080; W = 240 }
  )
  $messages = @(
    @{ From = "Admin"; To = "AdminPage"; Y = 270; Text = "Click Add Photo" },
    @{ From = "AdminPage"; To = "Image Picker"; Y = 360; Text = "Pick image" },
    @{ From = "Image Picker"; To = "AdminPage"; Y = 440; Text = "Return bytes"; Dashed = $true },
    @{ From = "AdminPage"; To = "Supabase Storage"; Y = 540; Text = "uploadBinary(fileName, bytes)" },
    @{ From = "Supabase Storage"; To = "AdminPage"; Y = 620; Text = "publicUrl"; Dashed = $true },
    @{ From = "AdminPage"; To = "Firestore user_photos"; Y = 720; Text = "metadata add(...)" },
    @{ From = "Firestore user_photos"; To = "AdminPage"; Y = 800; Text = "OK"; Dashed = $true },
    @{ From = "AdminPage"; To = "Admin"; Y = 900; Text = "Show success message"; Dashed = $true }
  )
  $canvas = Draw-SequenceFrame -Title "4.4.3 Sequence diagram - Admin Upload" -Caption "Figure 24. Admin upload sequence" -Participants $participants -Messages $messages
  Save-Canvas -Canvas $canvas -Path (Join-Path $OutputDir "sequence_admin_upload.png")
}

Draw-UseCaseDiagram
Draw-ErdDiagram
Draw-ActivityDiagram
Draw-SequenceBooking
Draw-SequenceChat
Draw-SequenceAdminUpload

Write-Output "PNG diagrams generated in $OutputDir"

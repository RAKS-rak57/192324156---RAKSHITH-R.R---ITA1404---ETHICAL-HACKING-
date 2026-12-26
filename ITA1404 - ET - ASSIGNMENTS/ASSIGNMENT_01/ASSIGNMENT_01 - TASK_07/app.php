<?php
session_start();
if (!isset($_SESSION['uid'])) $_SESSION['uid']=1;
$patients=[101=>'Dummy Patient A',102=>'Dummy Patient B',103=>'Dummy Patient C'];
$path=parse_url($_SERVER['REQUEST_URI'])['path'];
function h($s){return htmlspecialchars($s);}
if ($path=='/login.php'){
  if ($_SERVER['REQUEST_METHOD']=='POST'){ $_SESSION['user']=$_POST['username']??''; header('Location: /index.php'); exit; }
  echo '<form method=post>User:<input name=username>Pass:<input name=password type=password><button>Login</button></form>';
} elseif ($path=='/index.php'){
  echo '<h1>SentryCare Patient Portal</h1><p>Welcome '.h($_SESSION['user']??'guest').'</p>';
  echo '<a href="/vuln_sqli.php?id=1">My record</a> | <a href="/vuln_xss.php?name=Guest">Search</a> | <a href="/appointments.php">Appointments</a> | <a href="/admin/">Admin</a>';
} elseif ($path=='/vuln_sqli.php'){
  $id=$_GET['id']??'1';
  $pdo=new PDO('sqlite::memory:');$pdo->exec("CREATE TABLE p(id INT,name TEXT)");
  foreach($patients as $k=>$v)$pdo->exec("INSERT INTO p VALUES($k,'".addslashes($v)."')");
  try{ $r=$pdo->query("SELECT * FROM p WHERE id=$id"); echo '<pre>'; foreach($r as $row) echo h($row['name'])."\n"; echo '</pre>'; }
  catch(Exception $e){ echo 'DB error: '.h($e->getMessage()); }
} elseif ($path=='/vuln_xss.php'){
  echo '<h2>Results for: '.($_GET['name']??'').'</h2>'; // reflected, intentionally unescaped
} elseif ($path=='/appointments.php'){
  if (($_GET['uid']??$_SESSION['uid'])!=$_SESSION['uid'] && !isset($_GET['confirm_idor'])) { /* logic flaw: no ownership check enforced */ }
  $uid=$_GET['uid']??$_SESSION['uid'];
  echo '<h2>Appointments for patient '.h($uid).'</h2><p>'.h($patients[$uid]??'Unknown').' - Dr. Demo, 10:00 AM</p>';
  echo '<p>Book another: <a href="/book.php?doctor=1&slot=2026-12-30T10:00">10:00</a> <a href="/book.php?doctor=1&slot=2026-12-30T10:00">(same slot, different patient allowed - logic flaw)</a></p>';
} elseif ($path=='/book.php'){
  echo 'Booked slot '.h($_GET['slot']??'').' with doctor '.h($_GET['doctor']??'').' (no double-booking check - business logic flaw)';
} elseif ($path=='/admin/'){
  http_response_code(401); header('WWW-Authenticate: Basic realm="x"'); echo 'Admin area';
} elseif ($path=='/backup.sql'){
  echo "-- dummy backup\nINSERT INTO patients VALUES(1,'Dummy Patient A');";
} elseif ($path=='/.git/config'){
  http_response_code(404); echo 'Not Found';
} else { http_response_code(404); echo 'Not Found'; }

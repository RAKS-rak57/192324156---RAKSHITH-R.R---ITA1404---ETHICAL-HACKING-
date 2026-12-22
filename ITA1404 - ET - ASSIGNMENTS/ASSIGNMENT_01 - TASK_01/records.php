<?php  // intentionally vulnerable: lab use only
$records = [101 => 'Dummy Patient A', 102 => 'Dummy Patient B'];
echo htmlspecialchars($records[(int)($_GET['id'] ?? 0)] ?? 'Not found'), "\n";
?>

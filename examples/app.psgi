use strict;
use warnings;
use FindBin;
use lib "$FindBin::Bin/../lib";

use Uniform::HTMX::PSGI;

my $app = sub {
    my $env  = shift;
    my $path = $env->{PATH_INFO} || '/';

    my $htmx = Uniform::HTMX::PSGI->new($env);

    # Route: Main Page
if ($path eq '/' && !$htmx->is_htmx) {
        my $html = <<'HTML';
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Uniform::HTMX::PSGI Test App</title>
    <script src="https://unpkg.com/htmx.org@1.9.10"></script>
    <style>
        body { font-family: system-ui, sans-serif; margin: 2rem; max-width: 600px; line-height: 1.5; }
        .box { border: 1px solid #ccc; padding: 1rem; margin-top: 0.5rem; border-radius: 6px; background: #f9f9f9; }
        .success { background: #e6fffa; border-color: #38b2ac; }
        button { cursor: pointer; padding: 0.5rem 1rem; font-size: 0.9rem; }
    </style>
</head>
<body>
    <h1>Uniform::HTMX::PSGI Live Test</h1>

    <div>
        <h3>1. Inspection Test</h3>
        <button hx-post="/time" hx-target="#time-output">
            Get Server Time
        </button>
        <div id="time-output" class="box">Time will load here...</div>
    </div>

    <hr style="margin: 2rem 0;">

    <div>
        <h3>2. Response Manipulation & JSON Trigger Event</h3>
        <button hx-post="/trigger-test" hx-target="#trigger-output">
            Send HTMX Event & Reswap
        </button>
        <div id="trigger-output" class="box">Output area...</div>
    </div>

    <script>
        // Listen for the custom HX-Trigger client-side event emitted by PSGI backend
        document.body.addEventListener('htmxNotification', function(evt) {
            alert('Custom JS Event Fired!\nMessage: ' + evt.detail.message);
        });
    </script>
</body>
</html>
HTML
        return [ 200, [ 'Content-Type' => 'text/html; charset=utf-8' ], [ $html ] ];
    }

    # Route: Inspection Endpoint
    if ($path eq '/time') {
        my $time   = scalar localtime;
        my $target = $htmx->target // 'unknown';

        my $html = "<strong>Server Time:</strong> $time<br><em>HX-Target:</em> <code>$target</code>";
        my $res  = [ 200, [ 'Content-Type' => 'text/html' ], [ $html ] ];

        return $htmx->apply($res);
    }

    # Route: Response Header & JSON Payload Endpoint
    if ($path eq '/trigger-test') {
        $htmx->res_reswap('innerHTML')
             ->res_trigger('htmxNotification', { message => 'Hello from Uniform::HTMX::PSGI v0.16!' });

        my $html = "<div class='success'><strong>Success!</strong> Response returned and <code>HX-Trigger</code> set.</div>";
        my $res  = [ 200, [ 'Content-Type' => 'text/html' ], [ $html ] ];

        return $htmx->apply($res);
    }

    return [ 404, [ 'Content-Type' => 'text/plain' ], ['Not Found'] ];
};

$app;

#!/usr/bin/env perl

use strict;
use warnings;

use File::Spec::Functions qw(catfile);

my $path = catfile('tmp', 'example.txt');
print "Example path: $path\n";

module A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import {-# SOURCE #-} B

data A = A B

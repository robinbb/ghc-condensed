module DepA where

import Prelude  -- prelude-imports: no dump; list the names by hand

import {-# SOURCE #-} DepB

data A = A B

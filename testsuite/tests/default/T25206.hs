module T25206 where

import Prelude

import T25206_helper ()

mod1 x = pf
 where
  (_,pf) = properFraction x

module T25206 where

import Prelude (RealFrac(properFraction))

import T25206_helper ()

mod1 x = pf
 where
  (_,pf) = properFraction x

module ExportWarnings_base (
    x,
    {-# DEPRECATED "warn" #-} T(..),
    {-# WARNING "no warn" #-} B(B1),
    module Unwarned,
    {-# DEPRECATED [] #-} V(..)
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- `module Unwarned` exports B and B2 without a warning (B1 is in scope
-- as ExportWarnings_B.B1 only), beside the warned B(B1): a duplicate
-- export is an error unless one of the items is a module re-export.
import ExportWarnings_B (B(B1))
import ExportWarnings_B as Unwarned (B(B2))

x :: Bool
x = True

data T = T1 {y :: Int} | T2 {y :: Int}
newtype V = V ()

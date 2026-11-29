{-# LANGUAGE TemplateHaskell #-}
module TH_NestedSplicesFail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f2 y = [|| $y ||]

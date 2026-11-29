{-# LANGUAGE TemplateHaskell #-}
module TH_NestedSplicesFail4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f4 x = $( [|| 'y' ||] )

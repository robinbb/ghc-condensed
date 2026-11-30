{-# OPTIONS_GHC -fno-warn-orphans #-}
module Micro.DeepSeq where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Micro.Types

import Control.DeepSeq

instance NFData Tree where
  rnf Leaf = ()
  rnf (Fork a b) = rnf a `seq` rnf b `seq` ()


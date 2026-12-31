{-# LANGUAGE RelaxedLayout #-}

module ShouldFail where

import Prelude

f x = case x of
         False -> do
    { return x; }
         _ -> error "f: unexpected value"


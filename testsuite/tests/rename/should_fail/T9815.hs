{-# LANGUAGE RecordWildCards #-}
module T9815 where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype N = N Int deriving (Show)

foo = print N{..}

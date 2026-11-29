{-# LANGUAGE NamedWildCards #-}
module WildcardsInPatternAndExprSig where

import Prelude  -- prelude-imports: no dump; list the names by hand

bar (Just ([x :: _a] :: _) :: Maybe [_b]) (z :: _c) = [x, z] :: [_d]

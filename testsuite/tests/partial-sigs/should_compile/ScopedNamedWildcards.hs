{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}

module ScopedNamedWildcards where

import Data.Bool (Bool(False, True), not)
import Data.Function (const, ($))

test3 :: _
test3 x = const (let _x :: _b
                     _x = True in False) $
          const (let _x :: _b
                     _x = 'a' in True) $
          not x

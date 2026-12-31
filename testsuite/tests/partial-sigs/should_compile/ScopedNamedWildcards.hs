{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}

module ScopedNamedWildcards where

import Prelude

test3 :: _
test3 x = const (let _x :: _b
                     _x = True in False) $
          const (let _x :: _b
                     _x = 'a' in True) $
          not x

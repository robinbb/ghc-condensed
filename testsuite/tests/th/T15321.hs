{-# LANGUAGE TemplateHaskell #-}

module T15321 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: String
foo = test

bar :: String
bar = $(_ "baz")

{-# LANGUAGE TypeApplications #-}

module T13986 where

import Prelude

foo True = 10
foo _ = error "foo: unexpected argument"

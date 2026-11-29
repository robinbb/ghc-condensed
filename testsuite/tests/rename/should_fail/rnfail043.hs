{-# LANGUAGE TemplateHaskell #-}

-- Duplicate bindings introduced one at a time with TH
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f x = x

$([d| h x = x |])

f x = x

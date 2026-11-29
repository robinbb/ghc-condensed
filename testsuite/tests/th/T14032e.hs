{-# LANGUAGE TemplateHaskell #-}
module T14032e where

import Prelude  -- prelude-imports: no dump; list the names by hand

$([d| infix 5 :*:
      data a :*: b = a :*: b
    |])

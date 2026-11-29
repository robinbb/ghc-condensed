{-# LANGUAGE TemplateHaskell #-}
module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A

$([d| bar = $(return foo) |])

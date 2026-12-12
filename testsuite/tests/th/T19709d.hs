{-# LANGUAGE TemplateHaskell #-}

module T19709d where

import Prelude  -- prelude-imports: no dump; list the names by hand

$( case drop 1 "hello" of "hello" -> return [] )

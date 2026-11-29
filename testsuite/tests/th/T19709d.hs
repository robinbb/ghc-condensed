{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -Wincomplete-patterns #-}

module T19709d where

import Prelude  -- prelude-imports: no dump; list the names by hand

$( case tail "hello" of "hello" -> return [] )

{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

decls = [d| data D = MkD { foo :: Int }
            blargh = $(const [| 0 |] foo) |]

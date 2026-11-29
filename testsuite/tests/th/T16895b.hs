{-# LANGUAGE TemplateHaskell #-}

module T16895b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

main = print $(infixE Nothing [|id id|] (Just [|2|]))

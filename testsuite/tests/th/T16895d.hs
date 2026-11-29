{-# LANGUAGE TemplateHaskell #-}

module T16895d where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

main = print $(infixE (Just [|1|]) [|(id id)|] (Just [|2|]))

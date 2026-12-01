{-# LANGUAGE TemplateHaskell #-}
module TH where

import Prelude  -- prelude-imports: no dump; list the names by hand


spliceMe = [| (\xs -> tail xs ++ init xs) |]

 {-# LANGUAGE TemplateHaskell #-}
 module Library where

import Prelude  -- prelude-imports: no dump; list the names by hand

import TH

main = print ($(spliceMe) [1, 2])

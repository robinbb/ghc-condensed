{-# LANGUAGE RecordWildCards #-}
module Main where

import System.IO (print)

import qualified T5592a as MR (MyRecord(MyRecord, field))

main
  = do { let field = "Hello, world!"
             rec = MR.MyRecord {..}
       ; print rec }

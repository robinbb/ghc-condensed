module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import WaiAppStatic.CmdLine (runCommandLine)

main :: IO ()
main = runCommandLine (const id)

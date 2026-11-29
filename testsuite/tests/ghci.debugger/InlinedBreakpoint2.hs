module InlinedBreakpoint2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import InlinedBreakpoint1

main :: IO ()
main = do
  putStrLn rul
  inl
  putStrLn "done"

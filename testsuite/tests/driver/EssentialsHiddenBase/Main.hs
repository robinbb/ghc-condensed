-- Compiled with package p alone visible. The derived instances and the
-- literals need known entities, which GHC finds through the GHC.Essentials of
-- the hidden base that p depends on.
module Main (main) where

import P

data U = U Int deriving (Show, Eq)

main :: IO ()
main = do
  print [U (3 + 1), U 7]
  print (U 4 == U (3 + 1))

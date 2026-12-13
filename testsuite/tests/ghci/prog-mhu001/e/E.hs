module E (main, foo, Test(..), myCustomMain) where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo = 5

bar = 10

main = do
  print bar
  print foo

class Test a where
  test :: a -> String

instance Test Int where
  test = show

data E = E

_eId E = E

instance Test E where
  test E = "E"

myCustomMain = do
  putStrLn "Entry point via -main-is"

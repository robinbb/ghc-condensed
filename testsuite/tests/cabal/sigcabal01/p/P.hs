module P where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Map

foo = do
    let x = insert 0 "foo"
          . delete 1
          . insert 1 undefined
          . insert (6 :: Int) "foo"
          $ empty
    print (member 1 x)
    print (toList x)
    print x

module T10045 where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype Meta = Meta ()

foo (Meta ws1) =
     let copy :: _
         copy w _from = copy w True
     in copy ws1 False

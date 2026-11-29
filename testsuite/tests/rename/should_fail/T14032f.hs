
module T14032f where

import Prelude  -- prelude-imports: no dump; list the names by hand

f $ a = f a

type f $$ a = f a

infix 0 type $  -- This should be `data` instead of `type`
infix 0 data $$ -- This should be `type` instead of `data`

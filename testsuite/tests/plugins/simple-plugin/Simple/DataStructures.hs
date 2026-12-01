
module Simple.DataStructures where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Data

data ReplaceWith = ReplaceWith String
                 deriving (Data, Typeable)
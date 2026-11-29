module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! Using a type constructor as a class name

f :: Integer i => i 
f =               0    

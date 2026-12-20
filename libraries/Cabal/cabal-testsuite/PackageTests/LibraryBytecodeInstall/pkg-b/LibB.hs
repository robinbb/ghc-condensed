module LibB where

import Prelude  -- prelude-imports: no dump; list the names by hand
import LibA (libAValue)

-- Use both C function and imported Haskell function
libBValue :: Int
libBValue = fromIntegral $ fromIntegral libAValue + 1



module M where

import Prelude

-- GHC's GHC.Parser.PostProcess had a piece of code like this

f :: IO ()
f
 | True = do
 let _x = ()
     _y = ()
 return ()
 | True = return ()


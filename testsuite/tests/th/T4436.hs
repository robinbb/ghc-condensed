{-# OPTIONS -XTemplateHaskell #-} 
module TH( x ) where 
import Control.Monad (Monad(return))
import Language.Haskell.TH

x = $(return (LitE (StringL "hello\ngoodbye\nand then")))
 




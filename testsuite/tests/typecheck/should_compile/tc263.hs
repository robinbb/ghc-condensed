
-- Get a non-incoherent instance from that file
import Control.Monad (Monad(return))
import Data.Int (Int)
import Prelude (undefined)
import Tc263_Help

instance C [a] b where foo = undefined
instance C a Int where foo = undefined

y :: ([Int],Int)
y = foo

main = return ()

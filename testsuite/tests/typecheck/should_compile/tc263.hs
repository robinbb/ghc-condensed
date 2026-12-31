
-- Get a non-incoherent instance from that file
import Prelude
import Tc263_Help

instance C [a] b where foo = undefined
instance C a Int where foo = undefined


main = return ()

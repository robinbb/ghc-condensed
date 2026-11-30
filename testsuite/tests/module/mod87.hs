-- !!! Trying to use constructors of abstractly imported type.
module M where
import Data.Eq ((==))
import Prelude (fromInteger, fromRational, negate)
import Prelude(Either)
x = Left 'a'

-- !!! Honouring qualified imports lists
-- was: Known bug: Qualified import ignores import list
module M where
import Data.Eq ((==))
import Prelude (fromInteger, fromRational, negate)
import qualified Prelude (map)
x = Prelude.Left 'a'

module Network.HTTP.Date.Types (
    HTTPDate,
    hdYear,
    hdMonth,
    hdDay,
    hdHour,
    hdMinute,
    hdSecond,
    hdWkday,
    defaultHTTPDate,
) where

import Prelude (fromInteger)

import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Int (Int)
import Text.Show (Show)

-- |
--   Data structure for HTTP Date. This value should be specified
--   with 'defaultHTTPDate' and its field labels.
data HTTPDate = HTTPDate
    { hdYear :: !Int
    , hdMonth :: !Int
    , hdDay :: !Int
    , hdHour :: !Int
    , hdMinute :: !Int
    , hdSecond :: !Int
    , hdWkday :: !Int
    }
    deriving (Eq, Show, Ord)

-- |
--   A default value for 'HTTPDate'.

-- 1970/1/1 is Thu (4)
defaultHTTPDate :: HTTPDate
defaultHTTPDate = HTTPDate 1970 1 1 0 0 0 4

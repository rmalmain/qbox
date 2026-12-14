#ifndef GS_LUA_INTEGER_H
#define GS_LUA_INTEGER_H

#include <cci_configuration>
#include <cstdint>
#include <limits>
#include <type_traits>
#include <typeinfo>
#include <string>

namespace gs {

class LuaInteger {
    int64_t m_value = 0;

    template <typename T, typename... Rest>
    cci::cci_value convert_type(const std::type_info& type) const
    {
        if (type == typeid(T)) {
            T result{};
            if (convert(result)) {
                return cci::cci_value(result);
            }
            SC_REPORT_ERROR("LuaInteger", "integer cannot be converted");
            return {};
        }

        // continue while there are other types to handle
        if constexpr (sizeof...(Rest) > 0) {
            return convert_type<Rest...>(type);
        }

        return cci::cci_value(m_value);
    }

public:
    static constexpr const char* cci_key = "LuaInteger";
    LuaInteger() = default;
    explicit LuaInteger(int64_t value): m_value(value) {}
    int64_t get_value() const { return m_value; }

    template <typename T>
    bool convert(T& dst) const
    {
        // choose the correct underlying type depending whever T is signed or not
        using source_type = std::conditional_t<std::is_unsigned_v<T>, uint64_t, int64_t>;

        const auto value = static_cast<source_type>(m_value);
        if (value < std::numeric_limits<T>::lowest() || value > std::numeric_limits<T>::max()) {
            // if the integer does not fit in dst, return false
            return false;
        }

        dst = static_cast<T>(value);
        return true;
    }

    cci::cci_value convert(const std::type_info& type) const
    {
        return convert_type<char, signed char, unsigned char,   // char
                            short, unsigned short,              // short
                            int, unsigned int,                  // int
                            long, unsigned long,                // long
                            long long, unsigned long long,      // long long
                            float, double>(type);
    }
};

template <typename T>
bool cci_try_get(cci::cci_value::const_reference src, T& dst)
{
    if constexpr (std::is_integral_v<T> && !std::is_same_v<T, bool>) {
        if (src.is_int64()) {
            return LuaInteger{src.get_int64()}.convert(dst);
        }
    }

    return src.try_get(dst);
}

}

// LuaInteger <-> cci_value conversion
// LuaInteger is stored as an i64 in CCI.
template <>
struct cci::cci_value_converter<gs::LuaInteger> {
    static bool pack(cci::cci_value::reference dst, const gs::LuaInteger& src)
    {
        cci::cci_value value;
        value.set_int64(src.get_value());
        dst.set_map().push_entry(gs::LuaInteger::cci_key, value);
        return true;
    }

    static bool unpack(gs::LuaInteger& dst, cci::cci_value::const_reference src)
    {
        if (!src.is_map()) {
            return false;
        }

        const auto map = src.get_map();
        if (!map.has_entry(gs::LuaInteger::cci_key)) {
            return false;
        }

        dst = gs::LuaInteger{map.at(gs::LuaInteger::cci_key).get_int64()};
        return true;
    }
};

#endif

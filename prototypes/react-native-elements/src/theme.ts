import { createTheme } from '@rneui/themed';

// Approved Eating Kat palette. Keep aligned with canonical brand tokens in PR #1.
export const colors = {
  ink: '#29201D',
  cream: '#FFF9F4',
  blush: '#FFB8C4',
  rose: '#F7798B',
  white: '#FFFFFF',
  accentText: '#963E59',
} as const;

export const eatingKatTheme = createTheme({
  lightColors: {
    primary: colors.accentText,
    secondary: colors.rose,
    background: colors.cream,
    white: colors.white,
    black: colors.ink,
    grey0: colors.ink,
    grey5: colors.cream,
  },
  components: {
    Button: {
      buttonStyle: {
        backgroundColor: colors.ink,
        borderRadius: 16,
        paddingVertical: 14,
      },
      titleStyle: { color: colors.white, fontWeight: '600' },
    },
    Card: {
      containerStyle: {
        backgroundColor: colors.white,
        borderColor: colors.blush,
        borderRadius: 20,
        marginHorizontal: 0,
        padding: 16,
      },
    },
    Input: {
      inputContainerStyle: { borderBottomColor: colors.blush },
      inputStyle: { color: colors.ink },
    },
  },
});

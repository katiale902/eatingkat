import React from 'react';
import { SafeAreaView, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Button, Card, ThemeProvider } from '@rneui/themed';
import { colors, eatingKatTheme } from './src/theme';

const demoMeals = [
  { meal: 'Rice, tofu & cucumber', time: 'Breakfast', note: 'Ingredients are confirmed by the user' },
  { meal: 'Vegetable soup', time: 'Lunch', note: 'Remember to confirm broths, sauces and oils' },
];

function Screen() {
  return (
    <SafeAreaView style={styles.safe}>
      <ScrollView contentContainerStyle={styles.container}>
        <View style={styles.heading}>
          <Text style={styles.brand}>eating kat</Text>
          <Text style={styles.tagline}>Eat. Notice. Understand.</Text>
          <Text style={styles.caption}>UI CONCEPT · FICTIONAL EXAMPLES ONLY</Text>
        </View>

        <Card>
          <Card.Title>Good morning</Card.Title>
          <Text style={styles.paragraph}>
            A thoughtful food diary. You decide what each meal contains.
          </Text>
          <Button title="Log a meal" accessibilityLabel="Prototype log a meal button" disabled />
          <Text style={styles.helper}>Interactive meal entry is not implemented in this prototype.</Text>
        </Card>

        <Text style={styles.sectionTitle}>Today’s diary</Text>
        {demoMeals.map(({ meal, time, note }) => (
          <Card key={meal}>
            <Text style={styles.eyebrow}>{time}</Text>
            <Text style={styles.meal}>{meal}</Text>
            <Text style={styles.helper}>{note}</Text>
          </Card>
        ))}

        <Card>
          <Card.Title>Notice, don’t diagnose</Card.Title>
          <Text style={styles.paragraph}>
            Meal and symptom patterns can suggest questions to discuss with a clinician.
            They cannot identify allergies or establish causes.
          </Text>
        </Card>
      </ScrollView>
    </SafeAreaView>
  );
}

export default function App() {
  return <ThemeProvider theme={eatingKatTheme}><Screen /></ThemeProvider>;
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.cream },
  container: { maxWidth: 680, width: '100%', alignSelf: 'center', padding: 20, paddingBottom: 48 },
  heading: { paddingVertical: 24, alignItems: 'center' },
  brand: { color: colors.ink, fontWeight: '800', fontSize: 34, letterSpacing: -1.5 },
  tagline: { color: colors.accentText, fontSize: 14, marginTop: 8 },
  caption: { color: colors.ink, fontSize: 10, letterSpacing: 1.2, marginTop: 18 },
  paragraph: { color: colors.ink, fontSize: 15, lineHeight: 23, marginBottom: 15 },
  helper: { color: colors.ink, opacity: 0.7, fontSize: 12, lineHeight: 18, marginTop: 10 },
  sectionTitle: { color: colors.ink, fontSize: 22, fontWeight: '700', marginTop: 28, marginBottom: 4 },
  eyebrow: { color: colors.accentText, fontWeight: '600', fontSize: 12 },
  meal: { color: colors.ink, fontWeight: '600', fontSize: 18, marginTop: 6 },
});
